// ============================================================
//  Mapa.pde ? clase que define el ENTORNO y el minimapa.
//  Cada carrera crea su propio objeto Mapa. La carretera es la
//  misma en todos (asfalto, bordes, l?nea central y meta): lo
//  que cambia es el paisaje, la forma del minimapa y los deta-
//  lles que caen sobre el asfalto.
//
//  Mapa 1 = cl?sico, minimapa CIRCULAR verde (el original).
//  Mapa 2 = desierto, minimapa CUADRADO y m?s grande, con arena.
//  Mapa 3 = nieve, minimapa HEXAGONAL y el m?s grande, con hielo.
// ============================================================

final int FORMA_CIRCULO  = 0;
final int FORMA_CUADRADO = 1;
final int FORMA_HEXAGONO = 2;

class Mapa {
  int id;
  int forma;             // FORMA_CIRCULO, FORMA_CUADRADO o FORMA_HEXAGONO
  float mx, my;          // centro del minimapa
  float caja;            // lado del panel negro del minimapa
  float tam;             // radio / semilado / radio del hex?gono

  color cieloTop, cieloBottom, sol;
  color monte1, monte2;
  color sueloClaro, sueloOscuro;
  color bordeClaro, bordeOscuro;
  color asfaltoClaro, asfaltoOscuro;
  float solX, solY, solR;

  Mapa(int id) {
    this.id = id;
    if (id == 2) configurarDesierto();
    else if (id == 3) configurarNieve();
    else configurarClasico();
  }

  // ---------------- Mapa 1 (cl?sico) ----------------
  void configurarClasico() {
    forma = FORMA_CIRCULO;
    mx = BASE_W - 95;
    my = BASE_H - 95;
    caja = 155;
    tam = 58;

    cieloTop = color(12, 20, 45);
    cieloBottom = color(240, 150, 90);
    sol = color(255, 220, 90, 220);
    solX = BASE_W / 2 + 170;
    solY = HORIZONTE - 45;
    solR = 80;

    monte1 = color(30, 40, 60);
    monte2 = color(30, 40, 60);
    sueloClaro = color(38, 120, 62);
    sueloOscuro = color(32, 105, 55);
    bordeClaro = color(255);
    bordeOscuro = color(255, 55, 75);
    asfaltoClaro = color(60, 63, 76);
    asfaltoOscuro = color(52, 55, 67);
  }

  // ---------------- Mapa 2: desierto cuadrado ----------------
  void configurarDesierto() {
    forma = FORMA_CUADRADO;
    mx = BASE_W - 125;
    my = BASE_H - 125;
    caja = 200;            // m-s grande que el mapa 1
    tam = 74;

    cieloTop = color(52, 18, 58);
    cieloBottom = color(255, 170, 70);
    sol = color(255, 240, 150, 235);
    solX = BASE_W / 2 + 210;  // sol a la derecha, despejado (no detr-s de monta-as)
    solY = HORIZONTE - 55;
    solR = 95;

    monte1 = color(158, 72, 58);
    monte2 = color(112, 44, 46);
    sueloClaro = color(216, 180, 112);   // arena
    sueloOscuro = color(198, 160, 96);
    // Carretera igual en todos.
    bordeClaro = color(255);
    bordeOscuro = color(255, 55, 75);
    asfaltoClaro = color(60, 63, 76);
    asfaltoOscuro = color(52, 55, 67);
  }

  // ---------------- Mapa 3: nieve hexagonal ----------------
  void configurarNieve() {
    forma = FORMA_HEXAGONO;
    mx = BASE_W - 148;      // se corre m?s para que entre el panel mayor
    my = BASE_H - 148;
    caja = 244;            // el m?s grande de los tres
    tam = 94;              // radio del hex?gono

    cieloTop = color(8, 16, 46);
    cieloBottom = color(96, 140, 190);
    sol = color(232, 242, 255, 235);   // luna
    solX = BASE_W / 2 + 210;
    solY = HORIZONTE - 62;
    solR = 74;

    monte1 = color(64, 90, 126);
    monte2 = color(235, 245, 255);     // nieve en las cumbres
    sueloClaro = color(238, 246, 255);
    sueloOscuro = color(216, 231, 248);
    // Carretera igual en todos (solo cambian los detalles sobre ella).
    bordeClaro = color(255);
    bordeOscuro = color(255, 55, 75);
    asfaltoClaro = color(60, 63, 76);
    asfaltoOscuro = color(52, 55, 67);
  }

  // ---------------- Colores de la pista ----------------
  color suelo(boolean claro) { return claro ? sueloClaro : sueloOscuro; }
  color borde(boolean claro) { return claro ? bordeClaro : bordeOscuro; }
  color asfalto(boolean claro) { return claro ? asfaltoClaro : asfaltoOscuro; }

  // ---------------- Paisaje ----------------
  void dibujarCielo() {
    noStroke();
    for (int y = 0; y < HORIZONTE; y++) {
      float t = y / (float) HORIZONTE;
      fill(lerp(red(cieloTop), red(cieloBottom), t),
           lerp(green(cieloTop), green(cieloBottom), t),
           lerp(blue(cieloTop), blue(cieloBottom), t));
      rect(BASE_W / 2, y, BASE_W, 2);
    }

    if (id == 3) {
      // Luna, estrellas y nieve cayendo.
      fill(sol);
      ellipse(solX, solY, solR, solR);
      fill(cieloBottom);
      ellipse(solX + 16, solY - 10, solR * 0.20, solR * 0.20);
      ellipse(solX - 12, solY + 12, solR * 0.13, solR * 0.13);
      fill(255, 255, 255, 190);
      for (int i = 0; i < 42; i++) {
        float sx = (i * 137) % BASE_W;
        float sy = (i * 61) % 150;
        ellipse(sx, sy, 2, 2);
      }
      fill(255, 255, 255, 150);
      for (int i = 0; i < 30; i++) {
        float sx = (i * 97 + frameCount * 0.6) % BASE_W;
        float sy = (i * 43 + frameCount * 1.3) % 200;
        ellipse(sx, sy, 3, 3);
      }
      montanaNevada(60, 300, 92);
      montanaNevada(430, 260, 70);
      montanaNevada(790, 250, 100);
      pinoNevado(205, 44);
      pinoNevado(690, 38);
    } else {
      fill(sol);
      ellipse(solX, solY, solR, solR);
      if (forma == FORMA_CUADRADO) {
        // monta-as a la izquierda/centro; el sol queda despejado a la derecha
        mesa(-20, 260, 70);
        mesa(210, 220, 55);
        mesa(430, 170, 40);
        cactus(140, HORIZONTE, 36);
        cactus(360, HORIZONTE, 28);
        cactus(760, HORIZONTE, 32);
      } else {
        fill(monte1);
        triangle(0, HORIZONTE, 140, HORIZONTE - 70, 300, HORIZONTE);
        triangle(600, HORIZONTE, 760, HORIZONTE - 60, 900, HORIZONTE);
        fill(monte2);
        triangle(260, HORIZONTE, 430, HORIZONTE - 95, 610, HORIZONTE);
      }
    }
  }

  void mesa(float x, float w, float h) {
    noStroke();
    fill(monte1);
    quad(x - w / 2, HORIZONTE, x - w * 0.34, HORIZONTE - h,
         x + w * 0.34, HORIZONTE - h, x + w / 2, HORIZONTE);
    fill(monte2);
    rect(x, HORIZONTE - h, w * 0.68, 9);
  }

  void cactus(float x, float baseY, float h) {
    noStroke();
    fill(38, 96, 58);
    rect(x, baseY - h / 2, h * 0.18, h);
    rect(x - h * 0.22, baseY - h * 0.55, h * 0.34, h * 0.14);
    rect(x - h * 0.39, baseY - h * 0.42, h * 0.12, h * 0.30);
    rect(x + h * 0.22, baseY - h * 0.40, h * 0.34, h * 0.14);
    rect(x + h * 0.39, baseY - h * 0.27, h * 0.12, h * 0.30);
  }

  void montanaNevada(float x, float w, float h) {
    noStroke();
    fill(monte1);
    triangle(x - w / 2, HORIZONTE, x, HORIZONTE - h, x + w / 2, HORIZONTE);
    fill(monte2);
    triangle(x - w * 0.17, HORIZONTE - h * 0.66, x, HORIZONTE - h,
             x + w * 0.17, HORIZONTE - h * 0.66);
  }

  void pinoNevado(float x, float h) {
    noStroke();
    fill(26, 54, 68);
    triangle(x, HORIZONTE - h, x - h * 0.30, HORIZONTE, x + h * 0.30, HORIZONTE);
    fill(monte2);
    triangle(x, HORIZONTE - h, x - h * 0.16, HORIZONTE - h * 0.45,
             x + h * 0.16, HORIZONTE - h * 0.45);
  }

  // ---------------- Detalles sobre la carretera ----------------
  // Se llaman por cada banda, as- que se desplazan con la pista.
  // Tambi-n dibuja objetos al costado (arbustos/casas/carteles)
  // para que se entienda mejor la perspectiva y la velocidad.
  void dibujarDetalles(float zC, float zL) {
    int k = int((zC + zL) * 0.5 / SEG);
    float y = (yDe(zC) + yDe(zL)) * 0.5;
    float w = (wDe(zC) + wDe(zL)) * 0.5;
    float c = centroPista((zC + zL) * 0.5);
    float f = constrain(w / 140.0, 0.08, 1.6);
    noStroke();

    if (id == 1) {
      // Pasto/arbolitos al costado para dar sensaci-n de profundidad.
      if (k % 2 == 0) {
        arbusto(c - w - 42 * f, y, f, color(28, 110, 48));
        arbusto(c + w + 42 * f, y, f, color(22, 95, 42));
      }
      // Un molino de vez en cuando (sin casas).
      if (k % 9 == 2) {
        molino(c - w - 95 * f, y, f);
      }
      if (k % 11 == 6) {
        molino(c + w + 95 * f, y, f);
      }
    } else if (id == 2) {
      // Manchas de arena arrastradas sobre el asfalto.
      fill(216, 180, 112, 125);
      for (int i = 0; i < 3; i++) {
        float u = -0.62 + i * 0.58 + 0.18 * sin(k * 1.7 + i * 2.1);
        float px = c + u * w * 0.82;
        float py = y + 9 * sin(k * 0.9 + i);
        float s = 7 + 7 * abs(sin(k * 0.5 + i));
        ellipse(px, py, s * 2.4 * f, s * f);
      }
      if (k % 3 == 0) {
        roca(c - w - 38 * f, y, f);
      }
      if (k % 4 == 2) {
        roca(c + w + 38 * f, y, f);
      }
      if (k % 6 == 1) {
        cartel(c + w + 90 * f, y, f);
      }
    } else if (id == 3) {
      // Placas de hielo sobre el asfalto y bancos de nieve en los bordes.
      fill(176, 224, 255, 95);
      for (int i = 0; i < 2; i++) {
        float u = -0.48 + i * 0.9 + 0.22 * sin(k * 1.3 + i * 2.7);
        ellipse(c + u * w * 0.82, y + 6 * sin(k + i), 28 * f, 10 * f);
      }
      fill(244, 250, 255, 225);
      ellipse(c - w * 1.06, y, 16 * f, 7 * f);
      ellipse(c + w * 1.06, y, 16 * f, 7 * f);
      if (k % 2 == 0) {
        pinoCostado(c - w - 45 * f, y, f);
      }
      if (k % 3 == 1) {
        pinoCostado(c + w + 45 * f, y, f);
      }
      if (k % 6 == 4) {
        casa(c - w - 100 * f, y, f, color(210, 225, 240), color(120, 80, 90));
      }
    }
  }

  // Objetos de costado: ayudan a percibir perspectiva y velocidad.
  void arbusto(float x, float y, float f, color col) {
    noStroke();
    fill(col);
    ellipse(x, y, 26 * f, 16 * f);
    ellipse(x - 8 * f, y + 2 * f, 16 * f, 11 * f);
    ellipse(x + 8 * f, y + 2 * f, 16 * f, 11 * f);
  }

  void casa(float x, float y, float f, color pared, color techo) {
    float wCasa = 34 * f;
    float hCasa = 24 * f;
    noStroke();
    fill(pared);
    rect(x, y - hCasa * 0.35, wCasa, hCasa * 0.7);
    fill(techo);
    triangle(x - wCasa * 0.6, y - hCasa * 0.7, x, y - hCasa * 1.25, x + wCasa * 0.6, y - hCasa * 0.7);
    fill(255, 240, 150);
    rect(x, y - hCasa * 0.25, wCasa * 0.22, hCasa * 0.22);
  }

  void roca(float x, float y, float f) {
    noStroke();
    fill(150, 120, 90);
    ellipse(x, y, 24 * f, 12 * f);
    fill(170, 140, 110);
    ellipse(x - 4 * f, y - 2 * f, 12 * f, 7 * f);
  }

  void cartel(float x, float y, float f) {
    noStroke();
    fill(120, 90, 60);
    rect(x, y - 18 * f, 4 * f, 36 * f);
    fill(255, 230, 80);
    rect(x, y - 34 * f, 26 * f, 14 * f);
    fill(40);
    textAlign(CENTER, CENTER);
    textSize(max(6, 7 * f));
    text("!", x, y - 34 * f);
  }

  void pinoCostado(float x, float y, float f) {
    noStroke();
    fill(70, 45, 30);
    rect(x, y - 10 * f, 6 * f, 20 * f);
    fill(34, 90, 70);
    triangle(x, y - 44 * f, x - 16 * f, y - 10 * f, x + 16 * f, y - 10 * f);
    fill(230, 245, 255);
    triangle(x, y - 44 * f, x - 8 * f, y - 28 * f, x + 8 * f, y - 28 * f);
  }

  void molino(float x, float y, float f) {
    float h = 52 * f;
    float wM = 18 * f;
    noStroke();
    // torre
    fill(235, 225, 200);
    quad(x - wM*0.6, y, x + wM*0.6, y, x + wM*0.35, y - h, x - wM*0.35, y - h);
    // techo
    fill(170, 70, 60);
    triangle(x - wM*0.55, y - h, x + wM*0.55, y - h, x, y - h - 14*f);
    // puerta
    fill(90, 60, 40);
    rect(x, y - 7*f, 6*f, 14*f);
    // aspas
    stroke(245, 240, 230);
    strokeWeight(max(1, 2*f));
    float cy = y - h + 2*f;
    float r = 18*f;
    line(x - r, cy, x + r, cy);
    line(x, cy - r, x, cy + r);
    noStroke();
    fill(90, 60, 40);
    ellipse(x, cy, 4*f, 4*f);
  }

  // ---------------- Minimapa ----------------
  void dibujarMinimapa(Rival[] rivales, float dJugador) {
    pushMatrix();
    translate(mx, my);

    noStroke();
    fill(0, 0, 0, 175);
    rect(0, 0, caja, caja);

    noFill();
    stroke(120, 130, 150);
    strokeWeight(3);
    dibujarForma(tam);
    stroke(0, 229, 255, 110);
    dibujarForma(tam * 0.72);

    dibujarMeta();

    noStroke();
    for (int i = 0; i < RIVALES; i++) {
      float t = (rivales[i].dist % CIRC) / CIRC;
      float[] p = punto(t, tam * (0.82 + i * 0.03));
      fill(rivales[i].col);
      ellipse(p[0], p[1], 8, 8);
    }
    float tJ = (dJugador % CIRC) / CIRC;
    float[] pJ = punto(tJ, tam * 0.90);
    fill(0, 229, 255);
    ellipse(pJ[0], pJ[1], 9, 9);

    fill(255, 230, 0);
    textSize(14);
    text("META", 0, -tam - 18);
    fill(255);
    textSize(12);
    text("MAPA " + id, 0, tam + 16);
    popMatrix();
  }

  void dibujarForma(float r) {
    if (forma == FORMA_CIRCULO) {
      ellipse(0, 0, r * 2, r * 2);
    } else if (forma == FORMA_CUADRADO) {
      rect(0, 0, r * 2, r * 2);
    } else {
      float h = r * 0.8660254;
      beginShape();
      vertex(r * 0.5, -h);
      vertex(r, 0);
      vertex(r * 0.5, h);
      vertex(-r * 0.5, h);
      vertex(-r, 0);
      vertex(-r * 0.5, -h);
      endShape(CLOSE);
    }
  }

  // Meta a cuadros arriba del circuito, igual que en los otros mapas.
  void dibujarMeta() {
    float ri = tam * 0.58;
    float ro = tam * 1.06;
    noStroke();
    fill(255, 230, 0);
    rect(0, -(ri + ro) / 2, 16, ro - ri);
    for (int k = 0; k < 6; k++) {
      float r = ri + (k + 0.5) * (ro - ri) / 6;
      fill((k % 2 == 0) ? color(255) : color(12));
      rect(0, -r, 13, (ro - ri) / 6);
    }
    stroke(255, 230, 0);
    strokeWeight(3);
    line(-14, -ro, 14, -ro);
  }

  // Convierte el avance dentro de la vuelta (0..1) en un punto del mapa.
  // Siempre empieza arriba al medio y va en sentido horario, recorriendo
  // el per?metro a velocidad uniforme (sin frenos en las esquinas).
  float[] punto(float t, float r) {
    float u = (((t % 1.0) + 1.0) % 1.0);

    if (forma == FORMA_CIRCULO) {
      float a = -HALF_PI + u * TWO_PI;
      return new float[] { cos(a) * r, sin(a) * r };
    }

    if (forma == FORMA_CUADRADO) {
      float s = u * 4;
      float x, y;
      if (s < 0.5)      { x =  r * (2 * s);     y = -r; }
      else if (s < 1.5) { x =  r;                y =  r * (2 * s - 2); }
      else if (s < 2.5) { x =  r * (4 - 2 * s);  y =  r; }
      else if (s < 3.5) { x = -r;                y =  r * (6 - 2 * s); }
      else              { x =  r * (2 * s - 8);  y = -r; }
      return new float[] { x, y };
    }

    // Hex?gono: 6 lados de longitud r, empezando en el punto medio del
    // borde superior. 0.5r + 5r + 0.5r = 6r de per?metro.
    float h = r * 0.8660254;
    float d = u * 6 * r;
    float x, y, q;
    if (d < 0.5 * r)       { q = d / (0.5 * r);          x = q * 0.5 * r;         y = -h; }
    else if (d < 1.5 * r)  { q = (d - 0.5 * r) / r;      x = lerp(0.5 * r, r, q);  y = lerp(-h, 0, q); }
    else if (d < 2.5 * r)  { q = (d - 1.5 * r) / r;      x = lerp(r, 0.5 * r, q);  y = lerp(0, h, q); }
    else if (d < 3.5 * r)  { q = (d - 2.5 * r) / r;      x = lerp(0.5 * r, -0.5 * r, q); y = h; }
    else if (d < 4.5 * r)  { q = (d - 3.5 * r) / r;      x = lerp(-0.5 * r, -r, q); y = lerp(h, 0, q); }
    else if (d < 5.5 * r)  { q = (d - 4.5 * r) / r;      x = lerp(-r, -0.5 * r, q); y = lerp(0, -h, q); }
    else                   { q = (d - 5.5 * r) / (0.5 * r); x = lerp(-0.5 * r, 0, q); y = -h; }
    return new float[] { x, y };
  }
}
  }
}
