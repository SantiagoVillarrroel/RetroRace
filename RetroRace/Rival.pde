class Rival {
  int id;
  float dist; 
  float vel; 
  float x; 
  color col; 
  int golpe = 0; 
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
  void reiniciar(float distancia, float distJugador, float velJugador) {
    dist = distancia;
    vel = velocidadObjetivo(distJugador, velJugador);
    x = carrilObjetivo(distJugador);
    golpe = 0;
  }
  float bloqueo() {
    if (carrera < 2) return 0;
    float onda = sin(frameCount * 0.018 + id * 1.7);
    return constrain((onda - 0.15) * 2.2, 0, 1);
  }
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
  void empujar() {
    vel = min(vel + 0.6, topeVelocidad());
    golpe = 20;
  }
  boolean puedeSerChocado() {
    return golpe == 0;
  }
  void dibujar(float z) {
    float zDraw = max(z, -40);
    float f = 0.75 + 0.25 * escala(zDraw);
    float px = carrilX(x, zDraw);
    float py = yDe(zDraw) - 10 * f;
    dibujarAutoChico(px, py, f, col);
  }
}
