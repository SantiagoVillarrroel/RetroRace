// ============================================================
//  Interfaz.pde ? clase que dibuja TODO lo que se ve en pantalla
//  que no es la pista: HUD, menu, pausa, resultado, campe?n y
//  scanlines. As? RetroRace.pde queda dedicado a la l?gica de
//  carrera y es mucho mas corto y facil de leer.
// ============================================================

class Interfaz {
  String[] opciones = { "Despausa", "Reiniciar", "Empezar de nuevo de 0", "Salir" };
  int opcionPausa = 0;

  void mover(int delta) {
    opcionPausa = (opcionPausa + delta + opciones.length) % opciones.length;
  }

  void panel() {
    noStroke();
    fill(0, 0, 0, 205);
    rect(BASE_W / 2, BASE_H / 2, BASE_W, BASE_H);
  }

  // ---------------- HUD durante la carrera ----------------
  void dibujarHUD() {
    noStroke();
    fill(0, 0, 0, 185);
    rect(BASE_W / 2, 46, BASE_W, 92);

    textAlign(LEFT, CENTER);
    textSize(16);
    fill(0, 229, 255);
    text("CARRERA " + carrera + "/" + TOTAL_CARRERAS, 24, 22);
    text("VUELTA " + vueltaActual() + "/" + VUELTAS, 24, 48);
    text("VEL " + int(vel * 10), 24, 74);
    fill(255, 230, 0);
    text("PUESTO " + puestoActual(), 190, 22);
    if (choqueFlash > 0) {
      fill(255, 70, 70);
      text(golpeTexto, 190, 74);
    } else if (bonoCurvaFlash > 0) {
      fill(120, 255, 170);
      text("INTERIOR!", 190, 74);
    }
    // indicador de curva: muestra hacia dunde conviene doblar
    float c = curvaEn(dist);
    if (abs(c) > 0.12) {
      fill(120, 255, 170);
      textSize(14);
      String lado = (c > 0) ? "INTERIOR >>" : "<< INTERIOR";
      text(lado, 360, 22);
    }
    textAlign(CENTER, CENTER);
  }

  // ---------------- Menu inicial ----------------
  void dibujarMenu() {
    panel();
    fill(0, 229, 255);
    textSize(52);
    text("RETRO RACE", BASE_W / 2, BASE_H / 2 - 155);
    fill(255, 230, 0);
    textSize(19);
    text("A / D = MOVER     W = ACELERAR     P = PAUSA", BASE_W / 2, BASE_H / 2 - 78);
    fill(255, 46, 136);
    textSize(18);
    text("3 CARRERAS x 4 VUELTAS - 6 RIVALES - MINIMAPA", BASE_W / 2, BASE_H / 2 - 35);
    fill(200, 215, 235);
    textSize(16);
    text("Arrancas ultimo (P7). Mantene W para ir ganando velocidad", BASE_W / 2, BASE_H / 2 + 5);
    fill(120, 255, 170);
    textSize(15);
    text("Doblar por la parte INTERNA de la curva da mas avance para pasar rivales", BASE_W / 2, BASE_H / 2 + 40);
    fill(255);
    textSize(18);
    text("Presiona W para arrancar", BASE_W / 2, BASE_H / 2 + 95);
    fill(180, 210, 255);
    textSize(16);
    text("Presiona O para ver como jugar", BASE_W / 2, BASE_H / 2 + 135);
  }

  // ---------------- Menu inicial ----------------
    // ---------------- Menu de pausa ----------------
  void dibujarPausa() {
    panel();
    fill(0, 229, 255);
    textSize(46);
    text("PAUSA", BASE_W / 2, BASE_H / 2 - 150);
    fill(200, 215, 235);
    textSize(14);
    text("A / D = elegir     W = confirmar     P = despausar", BASE_W / 2, BASE_H / 2 - 100);

    for (int i = 0; i < opciones.length; i++) {
      boolean sel = (i == opcionPausa);
      fill(sel ? color(255, 230, 0) : color(170, 190, 215));
      textSize(sel ? 24 : 20);
      String marca = sel ? "> " : "  ";
      text(marca + opciones[i], BASE_W / 2, BASE_H / 2 - 35 + i * 48);
    }
  }

  // ---------------- Resultado de carrera ----------------
  void dibujarResultado() {
    panel();
    if (ganoCarrera) {
      fill(57, 255, 20);
      textSize(42);
      text("GANASTE!", BASE_W / 2, BASE_H / 2 - 70);
    } else {
      fill(255, 46, 136);
      textSize(42);
      text("PERDISTE", BASE_W / 2, BASE_H / 2 - 70);
    }
    fill(255);
    textSize(20);
    text("CARRERA " + carrera + " DE " + TOTAL_CARRERAS, BASE_W / 2, BASE_H / 2);
    fill(200, 215, 235);
    textSize(17);
    String accion = ganoCarrera ? "seguir" : "reintentar";
    text("Presiona W para " + accion, BASE_W / 2, BASE_H / 2 + 70);
  }

  // ---------------- Campeon ----------------
  void dibujarFinal() {
    panel();
    fill(255, 230, 0);
    textSize(56);
    text("CAMPEON!", BASE_W / 2, BASE_H / 2 - 80);
    fill(57, 255, 20);
    textSize(22);
    text("Ganaste las " + TOTAL_CARRERAS + " carreras", BASE_W / 2, BASE_H / 2);
    fill(255);
    textSize(18);
    text("Presiona W para jugar de nuevo", BASE_W / 2, BASE_H / 2 + 80);
  }

  // ---------------- Ayuda / como jugar ----------------
  void dibujarAyuda() {
    panel();
    fill(0, 229, 255);
    textSize(40);
    text("COMO JUGAR", BASE_W / 2, 95);

    textAlign(LEFT, CENTER);
    fill(255, 230, 0);
    textSize(18);
    text("Controles:", 120, 150);
    fill(230, 235, 245);
    textSize(16);
    text("A / D  = mover el auto a la izquierda y derecha", 140, 180);
    text("W      = acelerar (mantenelo para ganar velocidad)", 140, 205);
    text("P      = pausar la carrera", 140, 230);
    text("O      = abrir/cerrar esta ayuda desde el menu", 140, 255);

    fill(255, 230, 0);
    textSize(18);
    text("Objetivo:", 120, 295);
    fill(230, 235, 245);
    textSize(16);
    text("Sos el auto P7 (celeste) y arrancas ultimo. Tenes que llegar primero", 140, 325);
    text("en 4 vueltas. Si tomas la parte INTERNA de la curva, avanzas mas.", 140, 350);

    fill(255, 230, 0);
    textSize(18);
    text("Las 3 carreras:", 120, 395);
    fill(230, 235, 245);
    textSize(16);
    text("Carrera 1 - Circuito verde: carrera inicial para agarrar ritmo.", 140, 425);
    text("Carrera 2 - Desierto: los rivales te tapan y cuesta mas pasarlos.", 140, 450);
    text("Carrera 3 - Nieve: pista mas grande, rivales mas rapidos y dificiles.", 140, 475);
    text("Si ganas las 3 carreras, sos campeon.", 140, 505);

    textAlign(CENTER, CENTER);
    fill(255);
    textSize(18);
    text("Presiona cualquier tecla para volver al menu", BASE_W / 2, 585);
  }

  void dibujarScanlines() {
    stroke(0, 0, 0, 55);
    strokeWeight(2);
    for (int y = 0; y < BASE_H; y += 5) {
      line(0, y, BASE_W, y);
    }
    noStroke();
  }
}
