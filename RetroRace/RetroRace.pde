// ============================================================
//  RETRO RACE  —  vista recta estable + 3 mapas + menú de pausa
//  Proyecto individual · Diciembre 2026
// ============================================================
//  3 carreras de 4 vueltas en un circuito de 9000 unidades.
//  6 rivales con ritmos distintos que se van separando en la pista.
//  Cada rival es un objeto de la clase Rival (pestaña Rival.pde).
//  El entorno y el minimapa los dibuja la clase Mapa (Mapa.pde):
//  la carretera es igual en todos, pero el mapa 2 es cuadrado,
//  más grande y con otro paisaje (desierto).
//  Los menús, el HUD y el menú de pausa viven en Interfaz.pde.
//  Los rivales se dibujan del mismo tamaño que el auto del
//  jugador y en orden de lejos a cerca, sin capas parpadeantes.
//  Controles: A / D = mover el auto, W = acelerar.
// ============================================================

final int MENU = 0;
final int CORRIENDO = 1;
final int ENTRECARRERA = 2;
final int FINAL = 3;
final int PAUSA = 4;

final int TOTAL_CARRERAS = 3;
final int VUELTAS = 4;
final int RIVALES = 6;
final float CIRC = 9000;      // largo de una vuelta del circuito
final float MAX_JUGADOR = 18.0; // solo 1,5 más que el máximo de los rivales
final float MAX_RIVAL = 16.5;   // techo de velocidad en la carrera 1 y 2
final float MAX_RIVAL_C3 = 17.4; // techo en la carrera 3 (más rápidos)
final float BONO_C3 = 0.8;      // base extra en la carrera 3
final float HORIZONTE = 200;
final float SEG = 70;         // alto de cada segmento de pista
final int N_SEG = 16;

int estado = MENU;
int carrera = 1;
boolean ganoCarrera = false;
int golpe = 0;
int empuje = 0;
int choqueFlash = 0;           // aviso visual cuando hay contacto
String golpeTexto = "¡GOLPE!";  // cambia a ¡EMPUJÓN! en carreras 2 y 3

float vel = 0;
float turbo = 0;              // impulso que se va apagando
float dist = 0;
float xJugador = 0;           // -1 = izquierda, 1 = derecha

Rival[] rivales = new Rival[RIVALES];   // objetos de la clase Rival
Mapa mapa;                              // entorno + minimapa de la carrera
Interfaz ui;                            // menús, HUD y pausa
color[] colores = new color[RIVALES];
int[] orden = new int[RIVALES];

boolean izq = false;
boolean der = false;
boolean ace = false;

void setup() {
  size(900, 700);
  noSmooth();
  PFont fuente = createFont("Courier New", 18);
  textFont(fuente);
  textAlign(CENTER, CENTER);
  rectMode(CENTER);

  colores[0] = color(255, 46, 136);
  colores[1] = color(255, 180, 40);
  colores[2] = color(150, 110, 230);
  colores[3] = color(57, 255, 20);
  colores[4] = color(240, 240, 250);
  colores[5] = color(255, 120, 60);

  // Cada auto rival se crea como un objeto de la clase Rival.
  for (int i = 0; i < RIVALES; i++) {
    rivales[i] = new Rival(i, colores[i]);
  }
  mapa = new Mapa(carrera);   // arranca con el mapa de la carrera 1
  ui = new Interfaz();
}

void draw() {
  background(8, 10, 20);

  if (estado == CORRIENDO) {
    actualizarCarrera();
  }

  dibujarCielo();
  dibujarPista();
  dibujarRivales();
  dibujarJugador();
  ui.dibujarHUD();
  dibujarMinimapa();

  if (estado == MENU) {
    ui.dibujarMenu();
  } else if (estado == PAUSA) {
    ui.dibujarPausa();
  } else if (estado == ENTRECARRERA) {
    ui.dibujarResultado();
  } else if (estado == FINAL) {
    ui.dibujarFinal();
  }

  ui.dibujarScanlines();
}

// ---------------- Pausa ----------------
void pausar() {
  estado = PAUSA;
  ace = false;          // no seguimos acelerando mientras elegimos
  ui.opcionPausa = 0;   // siempre arranca en "Despausa"
}

void despausar() {
  estado = CORRIENDO;
  ace = false;
}

void ejecutarPausa() {
  int op = ui.opcionPausa;
  if (op == 0) {
    despausar();
  } else if (op == 1) {
    iniciarCarrera();                 // reinicia la carrera actual
  } else if (op == 2) {
    carrera = 1;                      // campeonato desde cero
    ganoCarrera = false;
    iniciarCarrera();
  } else {
    exit();                           // "Salir" cierra el sketch
  }
}

// ------------------------------------------------------------
//  Lógica de carrera
// ------------------------------------------------------------
void iniciarCarrera() {
  vel = 4.5;    // largada lenta: vas ganando velocidad con W
  turbo = 0;
  dist = 0;
  xJugador = 0;
  golpe = 0;
  empuje = 0;
  choqueFlash = 0;
  golpeTexto = "¡GOLPE!";
  mapa = new Mapa(carrera);   // cada carrera usa su propio mapa

  // Parrilla tipo carrera: el jugador siempre sale último (P7).
  // Los bots ocupan P1..P6 con huecos distintos.
  for (int i = 0; i < RIVALES; i++) {
    rivales[i].reiniciar(320 - i * 45, dist, vel);   // 320, 275, 230, 185, 140, 95
  }
  estado = CORRIENDO;
}

// Distancia relativa FIRMADA dentro de la vuelta: va de -CIRC/2 a +CIRC/2.
// Así un rival que te da una vuelta vuelve a aparecer por detrás y te pasa,
// en vez de quedarse perdido 9000 unidades por delante.
float relZ(float dRival, float dJugador) {
  float z = (dRival - dJugador) % CIRC;
  if (z > CIRC * 0.5) z -= CIRC;
  if (z < -CIRC * 0.5) z += CIRC;
  return z;
}

void actualizarCarrera() {
  // A / D mueven el auto de lado
  if (izq) xJugador -= 0.022;
  if (der) xJugador += 0.022;
  xJugador = constrain(xJugador, -0.9, 0.9);

  // W acelera DESPACIO: arrancás lento y vas ganando velocidad de a poco.
  // Sin W el auto baja suavemente. El turbo del empuje se apaga solo.
  if (ace) {
    vel += 0.055;
  } else {
    vel = max(vel - 0.035, 0);
  }
  vel = min(vel, MAX_JUGADOR + turbo);
  turbo = max(0, turbo - 0.03);

  dist += vel;
  if (golpe > 0) golpe--;
  if (empuje > 0) empuje--;
  if (choqueFlash > 0) choqueFlash--;

  float meta = VUELTAS * CIRC;
  float maxRival = 0;

  for (int i = 0; i < RIVALES; i++) {
    Rival r = rivales[i];
    r.actualizar(dist, vel);              // avanza con su ritmo, sin saltos
    maxRival = max(maxRival, r.dist);

    float z = relZ(r.dist, dist);         // relativo a la vuelta, con vuelta dada
    float dx = abs(xJugador - r.x);
    // Margen más ancho para que la colisión SÍ se sienta al chocar.
    if (dx < 0.34) {
      // Un rival te choca DESDE ATRÁS. Solo cambia la velocidad:
      // nunca se mueve dist, para que nadie aparezca de golpe.
      if (z >= -100 && z < 0 && empuje == 0) {
        if (carrera >= 2) {
          // Carreras 2 y 3: te quita velocidad para no dejarte pasar.
          vel = max(vel - 1.4, 0);
          turbo = 0;
          golpeTexto = "¡EMPUJÓN!";
        } else {
          // Carrera 1: empujón hacia adelante con turbo.
          vel = min(vel + 1.2, MAX_JUGADOR + 2.0);
          turbo = 2.0;
          golpeTexto = "¡GOLPE!";
        }
        empuje = 30;
        choqueFlash = 20;
      }
      // Vos lo chocás POR DETRÁS: él acelera un poco y vos perdés velocidad.
      // Sin saltos de distancia: hay que esquivarlo para pasarlo.
      else if (z >= 0 && z < 100 && r.puedeSerChocado()) {
        r.empujar();
        vel = max(vel * 0.86, 0);
        golpe = 20;
        golpeTexto = "¡GOLPE!";
        choqueFlash = 20;
      }
    }
  }

  if (dist >= meta || maxRival >= meta) {
    ganoCarrera = (dist >= meta && dist > maxRival);
    if (ganoCarrera && carrera == TOTAL_CARRERAS) {
      estado = FINAL;
    } else {
      estado = ENTRECARRERA;
    }
  }
}

int vueltaActual() {
  return min(int(dist / CIRC) + 1, VUELTAS);
}

int puestoActual() {
  int puesto = 1;
  for (int i = 0; i < RIVALES; i++) {
    if (rivales[i].dist > dist) puesto++;
  }
  return puesto;
}

// ------------------------------------------------------------
//  Proyección SIN divisiones por cero:
//  z siempre es >= 0, así que la vista nunca se bugea.
// ------------------------------------------------------------
float escala(float z) { return 1.0 / (1.0 + z * 0.012); }
float yDe(float z) { return HORIZONTE + (height - HORIZONTE) * escala(z); }
float wDe(float z) { return 40 + 330 * escala(z); }
// El carril se calcula como fracción del ancho REAL de la pista en ese z.
// Así ningún rival se sale del asfalto, ni cerca ni en el horizonte.
float carrilX(float lane, float z) {
  return width / 2 + lane * wDe(z) * 0.82;
}

// ------------------------------------------------------------
//  Dibujo del mundo
// ------------------------------------------------------------
// El paisaje lo elige la clase Mapa según la carrera.
void dibujarCielo() {
  mapa.dibujarCielo();
}

// Dibuja una franja de pista entre dos distancias (cerca y lejos).
void dibujarBanda(float zCerca, float zLejano) {
  float yC = yDe(zCerca);
  float yL = yDe(zLejano);
  float wC = wDe(zCerca);
  float wL = wDe(zLejano);
  boolean claro = (int((zCerca + zLejano) * 0.5 / SEG) % 2 == 0);

  noStroke();
  fill(mapa.suelo(claro));   // verde en el mapa 1, arena en el mapa 2
  quad(0, yL, width, yL, width, yC, 0, yC);

  fill(mapa.borde(claro));   // bordes de la carretera: iguales en todos
  quad(width / 2 - wL - 18, yL, width / 2 - wL, yL,
       width / 2 - wC - 10, yC, width / 2 - wC, yC);
  quad(width / 2 + wL, yL, width / 2 + wL + 18, yL,
       width / 2 + wC + 10, yC, width / 2 + wC, yC);

  fill(mapa.asfalto(claro)); // asfalto: el mismo en todos los mapas
  quad(width / 2 - wL, yL, width / 2 + wL, yL,
       width / 2 + wC, yC, width / 2 - wC, yC);

  if (claro) {
    fill(255, 230, 0);
    quad(width / 2 - 5, yL, width / 2 + 5, yL,
         width / 2 + 3, yC, width / 2 - 3, yC);
  }

  // La carretera es la misma, pero cada mapa deja sus detalles:
  // arena en el desierto, hielo y nieve en la montaña.
  mapa.dibujarDetalles(zCerca, zLejano);
}

void dibujarPista() {
  float off = dist % SEG;

  // De lejos a cerca. Todas las bandas tienen z >= 0:
  // no hay divisiones por cero ni fragmentos que se salten.
  for (int j = N_SEG; j >= 1; j--) {
    dibujarBanda((j - 1) * SEG + off, j * SEG + off);
  }
  // Esta última banda tapa siempre el borde inferior de la pantalla.
  dibujarBanda(0, off);

  // La misma meta del minimapa, ahora dibujada en la pista principal.
  dibujarLineaMeta();
}

// Dibuja la línea de meta a cuadros sobre el asfalto cuando se acerca.
// Está a CIRC unidades de distancia: se ve una vez por vuelta, igual que
// el cuadrito amarillo del minimapa.
void dibujarLineaMeta() {
  float z = CIRC - (dist % CIRC);
  if (z < 12 || z > 1500) return;   // fuera de la vista

  float zC = max(0, z - 10);        // borde cercano
  float zL = z + 10;                // borde lejano
  float yC = yDe(zC);
  float yL = yDe(zL);
  float wC = wDe(zC);
  float wL = wDe(zL);

  noStroke();
  int cols = 10;
  int rows = 2;
  for (int r = 0; r < rows; r++) {
    float za = zL + (zC - zL) * (r / (float) rows);
    float zb = zL + (zC - zL) * ((r + 1) / (float) rows);
    float ya = yDe(za);
    float yb = yDe(zb);
    float wa = wDe(za);
    float wb = wDe(zb);
    for (int c = 0; c < cols; c++) {
      float u0 = -1 + 2 * c / (float) cols;
      float u1 = -1 + 2 * (c + 1) / (float) cols;
      fill((r + c) % 2 == 0 ? color(255) : color(12, 12, 18));
      quad(width / 2 + u0 * wa, ya, width / 2 + u1 * wa, ya,
           width / 2 + u1 * wb, yb, width / 2 + u0 * wb, yb);
    }
  }

  // Bordes amarillos para que se distinga de las bandas de la pista.
  stroke(255, 230, 0);
  strokeWeight(2);
  line(width / 2 - wL, yL, width / 2 - wC, yC);
  line(width / 2 + wL, yL, width / 2 + wC, yC);

  if (z < 700) {
    noStroke();
    fill(255, 230, 0);
    textAlign(CENTER, CENTER);
    textSize(16);
    text("META", width / 2, yL - 16);
  }
}

void dibujarRivales() {
  // Distancia relativa de cada rival DENTRO de la vuelta (puede ser negativa
  // si viene por detrás después de darte una vuelta).
  float[] zR = new float[RIVALES];
  for (int i = 0; i < RIVALES; i++) zR[i] = relZ(rivales[i].dist, dist);

  // Ordenar de lejos a cerca: se dibuja primero el más lejano (z grande)
  // y al final el más cercano (z chico o negativo).
  for (int a = 0; a < RIVALES; a++) orden[a] = a;
  for (int a = 0; a < RIVALES; a++) {
    for (int b = a + 1; b < RIVALES; b++) {
      if (zR[orden[a]] < zR[orden[b]]) {
        int t = orden[a];
        orden[a] = orden[b];
        orden[b] = t;
      }
    }
  }

  for (int k = 0; k < RIVALES; k++) {
    int i = orden[k];
    float z = zR[i];
    if (z < -60 || z > 1200) continue;   // fuera de vista
    rivales[i].dibujar(z);               // la clase se encarga de dibujarse
  }
}

void dibujarAutoChico(float x, float y, float f, color c) {
  float w = 52 * f;
  float h = 78 * f;
  noStroke();
  fill(0, 0, 0, 130);
  rect(x + 3, y + 4, w, h);
  fill(c);
  rect(x, y, w, h);
  fill(15, 20, 32);
  rect(x, y - 0.18 * h, w * 0.78, h * 0.30);
  rect(x, y + 0.22 * h, w * 0.78, h * 0.26);
  fill(255, 240, 140);
  rect(x - w * 0.33, y - h * 0.44, w * 0.16, h * 0.08);
  rect(x + w * 0.33, y - h * 0.44, w * 0.16, h * 0.08);
}

void dibujarJugador() {
  float x = width / 2 + xJugador * wDe(0) * 0.82;
  float y = height - 95;
  noStroke();
  fill(0, 0, 0, 140);
  rect(x + 5, y + 7, 66, 98);
  fill(0, 229, 255);
  rect(x, y, 62, 94);
  fill(15, 20, 32);
  rect(x, y - 18, 48, 28);
  rect(x, y + 20, 48, 24);
  fill(255, 240, 140);
  rect(x - 20, y - 45, 12, 7);
  rect(x + 20, y - 45, 12, 7);
}

// ------------------------------------------------------------
//  El minimapa lo dibuja la clase Mapa: círculo, cuadrado o
//  hexágono según la carrera. Todo lo demás (HUD y pantallas)
//  vive en la clase Interfaz (Interfaz.pde).
// ------------------------------------------------------------
void dibujarMinimapa() {
  mapa.dibujarMinimapa(rivales, dist);
}

// ------------------------------------------------------------
//  Teclado
// ------------------------------------------------------------
void keyPressed() {
  // P abre/cierra el menú de pausa desde la carrera.
  if (key == 'p' || key == 'P') {
    if (estado == CORRIENDO) pausar();
    else if (estado == PAUSA) despausar();
    return;
  }

  // En la pausa, A/D eligen opción y W confirma. El auto no se mueve.
  if (estado == PAUSA) {
    if (key == 'a' || key == 'A') ui.mover(-1);
    if (key == 'd' || key == 'D') ui.mover(1);
    if (key == 'w' || key == 'W') ejecutarPausa();
    return;
  }

  if (key == 'a' || key == 'A') izq = true;
  if (key == 'd' || key == 'D') der = true;
  if (key == 'w' || key == 'W') {
    ace = true;
    if (estado == MENU) {
      iniciarCarrera();
    } else if (estado == ENTRECARRERA) {
      if (ganoCarrera) {
        carrera++;
        if (carrera > TOTAL_CARRERAS) {
          carrera = 1;
          estado = MENU;
        } else {
          iniciarCarrera();
        }
      } else {
        iniciarCarrera();
      }
    } else if (estado == FINAL) {
      carrera = 1;
      estado = MENU;
    }
  }
}

void keyReleased() {
  if (key == 'a' || key == 'A') izq = false;
  if (key == 'd' || key == 'D') der = false;
  if (key == 'w' || key == 'W') ace = false;
}
