final int MENU = 0;
final int CORRIENDO = 1;
final int ENTRECARRERA = 2;
final int FINAL = 3;
final int PAUSA = 4;
final int AYUDA = 5;
final int TOTAL_CARRERAS = 3;
final int VUELTAS = 4;
final int RIVALES = 6;
final float CIRC = 9000; 
final float MAX_JUGADOR = 18.0; 
final float MAX_RIVAL = 16.5;
final float MAX_RIVAL_C3 = 17.4;
final float BONO_C3 = 0.8; 
final float HORIZONTE = 200;
final float SEG = 70; 
final int N_SEG = 16;
final int BASE_W = 900;
final int BASE_H = 700;
float escPantalla = 1;
float oxPantalla = 0;
float oyPantalla = 0;
int estado = MENU;
int carrera = 1;
boolean ganoCarrera = false;
int golpe = 0;
int empuje = 0;
int choqueFlash = 0;
String golpeTexto = "GOLPE!";
int bonoCurvaFlash = 0;
float vel = 0;
float turbo = 0; 
float dist = 0;
float xJugador = 0; 
Rival[] rivales = new Rival[RIVALES]; 
Mapa mapa;
Interfaz ui;  
color[] colores = new color[RIVALES];
int[] orden = new int[RIVALES];
boolean izq = false;
boolean der = false;
boolean ace = false;
void setup() {
  fullScreen();
  surface.setTitle("Retro Race");
  noSmooth();
  PFont fuente = createFont("Courier New", 18);
  textFont(fuente);
  textAlign(CENTER, CENTER);
  rectMode(CENTER);
  escPantalla = min(width / (float) BASE_W, height / (float) BASE_H);
  oxPantalla = (width - BASE_W * escPantalla) / 2.0;
  oyPantalla = (height - BASE_H * escPantalla) / 2.0;
  noCursor();
  colores[0] = color(255, 46, 136);
  colores[1] = color(255, 180, 40);
  colores[2] = color(150, 110, 230);
  colores[3] = color(57, 255, 20);
  colores[4] = color(240, 240, 250);
  colores[5] = color(255, 120, 60);
  for (int i = 0; i < RIVALES; i++) {
    rivales[i] = new Rival(i, colores[i]);
  }
  mapa = new Mapa(carrera); 
  ui = new Interfaz();
}
void draw() {
  background(10, 12, 24); // fondo general
  pushMatrix();
  translate(oxPantalla, oyPantalla);
  scale(escPantalla);
  clip(0, 0, BASE_W, BASE_H); 
  noStroke();
  fill(8, 10, 20);
  rect(BASE_W / 2, BASE_H / 2, BASE_W, BASE_H);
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
  } else if (estado == AYUDA) {
    ui.dibujarAyuda();
  } else if (estado == PAUSA) {
    ui.dibujarPausa();
  } else if (estado == ENTRECARRERA) {
    ui.dibujarResultado();
  } else if (estado == FINAL) {
    ui.dibujarFinal();
  }
  ui.dibujarScanlines();
  noClip();
  popMatrix();
}
// ---------------- Pausa ----------------
void pausar() {
  estado = PAUSA;
  ace = false; 
  ui.opcionPausa = 0;  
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
    iniciarCarrera(); 
  } else if (op == 2) {
    carrera = 1; 
    ganoCarrera = false;
    iniciarCarrera();
  } else {
    exit();
  }
}
void iniciarCarrera() {
  vel = 4.5;    // largada lenta: vas ganando velocidad con W
  turbo = 0;
  dist = 0;
  xJugador = 0;
  golpe = 0;
  empuje = 0;
  choqueFlash = 0;
  golpeTexto = "GOLPE!";
  mapa = new Mapa(carrera);
  for (int i = 0; i < RIVALES; i++) {
    rivales[i].reiniciar(320 - i * 45, dist, vel);   // 320, 275, 230, 185, 140, 95
  }
  estado = CORRIENDO;
}
float relZ(float dRival, float dJugador) {
  float z = (dRival - dJugador) % CIRC;
  if (z > CIRC * 0.5) z -= CIRC;
  if (z < -CIRC * 0.5) z += CIRC;
  return z;
}
float curvaEn(float d) {
  float t = (d % CIRC) / CIRC * TWO_PI;
  return 0.45 * sin(t) + 0.25 * sin(t * 2.0 + 0.8) + 0.10 * sin(t * 4.0);
}
float centroPista(float z) {
  float d = dist + z;
  float cLejos = curvaEn(d);
  float cCerca = curvaEn(dist);
  float mezcla = constrain(map(z, 0, 1200, 0.15, 1.0), 0, 1);
  float c = lerp(cCerca, cLejos, mezcla);
  float centro = BASE_W / 2 + c * wDe(z) * 0.40;
  float margen = wDe(z) + 40;
  return constrain(centro, margen, BASE_W - margen);
}
float ladoInterior() {
  float c = curvaEn(dist);
  if (abs(c) < 0.08) return 0;
 return (c > 0) ? 1 : -1;
}
void actualizarCarrera() {
 if (izq) xJugador -= 0.022;
  if (der) xJugador += 0.022;
  xJugador = constrain(xJugador, -0.9, 0.9);
  float curv = curvaEn(dist);
  float interior = ladoInterior();
  float bonusCurva = 0;
  if (interior != 0 && abs(curv) > 0.12) {
    float alineado = xJugador * interior; 
    if (alineado > 0.20) {
      bonusCurva = 0.55 * abs(curv) * constrain(alineado, 0, 0.9);
      if (frameCount % 20 == 0) bonoCurvaFlash = 18;
    } else if (alineado < -0.25) {
      bonusCurva = -0.25 * abs(curv) * constrain(-alineado, 0, 0.9);
    }
  }
  if (ace) {
    vel += 0.055;
  } else {
    vel = max(vel - 0.035, 0);
  }
  float tope = MAX_JUGADOR + turbo + bonusCurva;
  vel = min(vel, max(4.0, tope));
  turbo = max(0, turbo - 0.03);
  dist += vel;
  if (golpe > 0) golpe--;
  if (empuje > 0) empuje--;
  if (choqueFlash > 0) choqueFlash--;
  if (bonoCurvaFlash > 0) bonoCurvaFlash--;
  float meta = VUELTAS * CIRC;
  float maxRival = 0;
  for (int i = 0; i < RIVALES; i++) {
    Rival r = rivales[i];
    r.actualizar(dist, vel);             
    maxRival = max(maxRival, r.dist);
    float z = relZ(r.dist, dist);  
    float dx = abs(xJugador - r.x);
    if (dx < 0.34) {
    if (z >= -100 && z < 0 && empuje == 0) {
        if (carrera >= 2) {
          vel = max(vel - 1.4, 0);
          turbo = 0;
          golpeTexto = "EMPUJON!";
        } else {
          vel = min(vel + 1.2, MAX_JUGADOR + 2.0);
          turbo = 2.0;
          golpeTexto = "GOLPE!";
        }
        empuje = 30;
        choqueFlash = 20;
      }
      else if (z >= 0 && z < 100 && r.puedeSerChocado()) {
        r.empujar();
        vel = max(vel * 0.86, 0);
        golpe = 20;
        golpeTexto = "GOLPE!";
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
float escala(float z) { return 1.0 / (1.0 + z * 0.012); }
float yDe(float z) { return HORIZONTE + (BASE_H - HORIZONTE) * escala(z); }
float wDe(float z) { return 40 + 330 * escala(z); }
float carrilX(float lane, float z) {
  return centroPista(z) + lane * wDe(z) * 0.82;
}
void dibujarCielo() {
  mapa.dibujarCielo();
}
void dibujarBanda(float zCerca, float zLejano) {
  float yC = yDe(zCerca);
  float yL = yDe(zLejano);
  float wC = wDe(zCerca);
  float wL = wDe(zLejano);
  boolean claro = (int((zCerca + zLejano) * 0.5 / SEG) % 2 == 0);
  noStroke();
  fill(mapa.suelo(claro)); 
  quad(0, yL, BASE_W, yL, BASE_W, yC, 0, yC);
  float cC = centroPista(zCerca);
  float cL = centroPista(zLejano);
  fill(mapa.borde(claro));
  quad(cL - wL - 18, yL, cL - wL, yL,
       cC - wC - 10, yC, cC - wC, yC);
  quad(cL + wL, yL, cL + wL + 18, yL,
       cC + wC + 10, yC, cC + wC, yC);
  fill(mapa.asfalto(claro)); 
  quad(cL - wL, yL, cL + wL, yL,
       cC + wC, yC, cC - wC, yC);
  if (claro) {
    fill(255, 230, 0);
    quad(cL - 5, yL, cL + 5, yL,
         cC + 3, yC, cC - 3, yC);
  }
  mapa.dibujarDetalles(zCerca, zLejano);
}
void dibujarPista() {
  float off = dist % SEG;
  for (int j = N_SEG; j >= 1; j--) {
    dibujarBanda((j - 1) * SEG + off, j * SEG + off);
  }
  dibujarBanda(0, off);
  dibujarLineaMeta();
}
void dibujarLineaMeta() {
  float z = CIRC - (dist % CIRC);
  if (z < 12 || z > 1500) return;  
  float zC = max(0, z - 10);     
  float zL = z + 10; 
  float yC = yDe(zC);
  float yL = yDe(zL);
  float wC = wDe(zC);
  float wL = wDe(zL);
  float cC = centroPista(zC);
  float cL = centroPista(zL);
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
    float ca = centroPista(za);
    float cb = centroPista(zb);
    for (int c = 0; c < cols; c++) {
      float u0 = -1 + 2 * c / (float) cols;
      float u1 = -1 + 2 * (c + 1) / (float) cols;
      fill((r + c) % 2 == 0 ? color(255) : color(12, 12, 18));
      quad(ca + u0 * wa, ya, ca + u1 * wa, ya,
           cb + u1 * wb, yb, cb + u0 * wb, yb);
    }
  }
  stroke(255, 230, 0);
  strokeWeight(2);
  line(cL - wL, yL, cC - wC, yC);
  line(cL + wL, yL, cC + wC, yC);
  if (z < 700) {
    noStroke();
    fill(255, 230, 0);
    textAlign(CENTER, CENTER);
    textSize(16);
    text("META", cL, yL - 16);
  }
}

void dibujarRivales() {
  float[] zR = new float[RIVALES];
  for (int i = 0; i < RIVALES; i++) zR[i] = relZ(rivales[i].dist, dist);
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
    if (z < -60 || z > 1200) continue;
    rivales[i].dibujar(z);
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
  float x = carrilX(xJugador, 0);
  float y = BASE_H - 95;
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
void dibujarMinimapa() {
  mapa.dibujarMinimapa(rivales, dist);
}
void keyPressed() {
  // P abre/cierra el men- de pausa desde la carrera.
  if (key == 'p' || key == 'P') {
    if (estado == CORRIENDO) pausar();
    else if (estado == PAUSA) despausar();
    return;
  }
  if (key == 'o' || key == 'O') {
    if (estado == MENU) { estado = AYUDA; return; }
    if (estado == AYUDA) { estado = MENU; return; }
  }
  if (estado == AYUDA) {
    estado = MENU;
    return;
  }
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
