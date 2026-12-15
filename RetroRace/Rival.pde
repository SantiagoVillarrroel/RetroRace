// ============================================================
//  Rival.pde ? clase de cada auto controlado por la computadora
//  Cada objeto guarda su distancia, velocidad, carril, color y
//  su propio enfriamiento de choque. As? el sketch principal
//  queda m?s corto y f?cil de leer.
//  Importante: ning?n choque cambia dist directamente. Todo se
//  hace con velocidad y con movimientos laterales suaves, para
//  que los autos nunca "teletransporten".
// ============================================================

class Rival {
  int id;             // 0 = P1 (el mas rapido), 5 = P6
  float dist;         // distancia total recorrida
  float vel;          // velocidad actual del bot
  float x;            // carril dentro de la carretera (-0.85 a 0.85)
  color col;          // color del auto
  int golpe = 0;      // enfriamiento cuando el jugador lo choca

  Rival(int id, color c) {
    this.id = id;
    this.col = c;
    this.dist = 0;
    this.vel = 0;
    this.x = 0;
  }

  float topeVelocidad() {
    return (carrera == 3) ? MAX_RIVAL_C3 : MAX_RIVAL;
  }

  // Coloca al rival en la parrilla de salida.
  void reiniciar(float distancia, float distJugador, float velJugador) {
    dist = distancia;
    vel = velocidadObjetivo(distJugador, velJugador);
    x = carrilObjetivo(distJugador);
    golpe = 0;
  }

  // Intensidad con la que ESTE bot intenta tapar al jugador (0 a 1).
  // Va en olas y con fase distinta por auto: no todos tapan a la vez
  // y siempre queda un momento/hueco para intentar pasar.
  float bloqueo() {
    if (carrera < 2) return 0;
    float onda = sin(frameCount * 0.018 + id * 1.7);
    return constrain((onda - 0.15) * 2.2, 0, 1);
  }

  // Velocidad que quiere llevar el bot. Carrera 1 y 2: techo 16,5.
  // Carrera 3: base +0,8 y techo 17,4. En carreras 2 y 3, solo
  // cuando la ola de bloqueo est? activa ajusta el ritmo para quedarse
  // apenas por delante. El resto del tiempo corre a su ritmo y se puede
  // pasar. Nunca salta de distancia.
  float velocidadObjetivo(float distJugador, float velJugador) {
    float base = 14.6 + (RIVALES - 1 - id) * 0.28;
    if (carrera == 3) base += BONO_C3;
    float tope = topeVelocidad();
    float ritmo = 0.45 * sin(frameCount * 0.007 + id * 1.1)
                + 0.15 * sin(frameCount * 0.0023 + id * 2.3);
    float objetivo = min(base + ritmo, tope);

    float b = bloqueo();
    if (b > 0) {
      float z = relZ(dist, distJugador);
      if (z > -120 && z < 260) {
        float deseada = velJugador + (z < 40 ? 0.45 : 0.10);
        objetivo = lerp(objetivo, constrain(deseada, 8.0, tope), b);
      }
    }
    return objetivo;
  }

  // Carril que quiere ocupar. En carreras 2 y 3 se acerca al carril
  // del jugador solo durante su ola de bloqueo, y nunca se pega del
  // todo (0,9), para que haya un hueco por el que esquivarlo.
  float carrilObjetivo(float distJugador) {
    float vaiven = sin(frameCount * 0.011 + id * 1.9)
                 + 0.35 * sin(frameCount * 0.004 + id * 2.7);
    float lane = constrain(vaiven * 0.62, -0.85, 0.85);
    float b = bloqueo();
    if (b > 0) {
      float z = relZ(dist, distJugador);
      if (z > -120 && z < 300) lane = lerp(lane, xJugador, b * 0.9);
    }
    return constrain(lane, -0.85, 0.85);
  }

  // Avanza un frame. La velocidad y el carril se acercan al objetivo
  // con un limite por frame: no hay saltos, el jugador puede esquivar.
  void actualizar(float distJugador, float velJugador) {
    float objetivoX = carrilObjetivo(distJugador);
    x += constrain(objetivoX - x, -0.018, 0.018);
    x = constrain(x, -0.85, 0.85);

    float objetivoV = velocidadObjetivo(distJugador, velJugador);
    vel += constrain(objetivoV - vel, -0.18, 0.18);
    vel = constrain(vel, 0, topeVelocidad());

    dist += vel;
    if (golpe > 0) golpe--;
  }

  // El jugador lo choc? por detras: acelera un poco para no dejarlo
  // pasar, pero sin sumar distancia (nadie se teletransporta).
  void empujar() {
    vel = min(vel + 0.6, topeVelocidad());
    golpe = 20;
  }

  boolean puedeSerChocado() {
    return golpe == 0;
  }

  // Dibuja el auto en la vista principal (z negativo = viene por detr?s).
  void dibujar(float z) {
    float zDraw = max(z, -40);
    float f = 0.75 + 0.25 * escala(zDraw);
    float px = carrilX(x, zDraw);
    float py = yDe(zDraw) - 10 * f;
    dibujarAutoChico(px, py, f, col);
  }
}
