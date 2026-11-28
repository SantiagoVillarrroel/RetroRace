// ============================================================
//  Interfaz.pde — clase que dibuja TODO lo que se ve en pantalla
//  que no es la pista: HUD, menú, pausa, resultado, campeón y
//  scanlines. Así RetroRace.pde queda dedicado a la lógica de
//  carrera y es mucho más corto y fácil de leer.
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
    rect(width / 2, height / 2, width, height);
  }

  // ---------------- HUD durante la carrera ----------------
  void dibujarHUD() {
    noStroke();
    fill(0, 0, 0, 185);
    rect(width / 2, 46, width, 92);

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
    }
    textAlign(CENTER, CENTER);
  }

  // ---------------- Menú inicial ----------------
  void dibujarMenu() {
    panel();
    fill(0, 229, 255);
    textSize(52);
    text("RETRO RACE", width / 2, height / 2 - 140);
    fill(255, 230, 0);
    textSize(19);
    text("A / D = MOVER     W = ACELERAR     P = PAUSA", width / 2, height / 2 - 55);
    fill(255, 46, 136);
    textSize(18);
    text("3 CARRERAS x 4 VUELTAS · 6 RIVALES · MINIMAPA", width / 2, height / 2 - 5);
    fill(200, 215, 235);
    textSize(16);
    text("Arrancás último (P7) y despacio. Mantené W para ir ganando velocidad", width / 2, height / 2 + 40);
    fill(255);
    textSize(18);
    text("Presioná W para arrancar", width / 2, height / 2 + 105);
  }

  // ---------------- Menú de pausa ----------------
  void dibujarPausa() {
    panel();
    fill(0, 229, 255);
    textSize(46);
    text("PAUSA", width / 2, height / 2 - 150);
    fill(200, 215, 235);
    textSize(14);
    text("A / D = elegir     W = confirmar     P = despausar", width / 2, height / 2 - 100);

    for (int i = 0; i < opciones.length; i++) {
      boolean sel = (i == opcionPausa);
      fill(sel ? color(255, 230, 0) : color(170, 190, 215));
      textSize(sel ? 24 : 20);
      String marca = sel ? "> " : "  ";
      text(marca + opciones[i], width / 2, height / 2 - 35 + i * 48);
    }
  }

  // ---------------- Resultado de carrera ----------------
  void dibujarResultado() {
    panel();
    if (ganoCarrera) {
      fill(57, 255, 20);
      textSize(42);
      text("¡GANASTE!", width / 2, height / 2 - 70);
    } else {
      fill(255, 46, 136);
      textSize(42);
      text("PERDISTE", width / 2, height / 2 - 70);
    }
    fill(255);
    textSize(20);
    text("CARRERA " + carrera + " DE " + TOTAL_CARRERAS, width / 2, height / 2);
    fill(200, 215, 235);
    textSize(17);
    String accion = ganoCarrera ? "seguir" : "reintentar";
    text("Presioná W para " + accion, width / 2, height / 2 + 70);
  }

  // ---------------- Campeón ----------------
  void dibujarFinal() {
    panel();
    fill(255, 230, 0);
    textSize(56);
    text("¡CAMPEÓN!", width / 2, height / 2 - 80);
    fill(57, 255, 20);
    textSize(22);
    text("Ganaste las " + TOTAL_CARRERAS + " carreras", width / 2, height / 2);
    fill(255);
    textSize(18);
    text("Presioná W para jugar de nuevo", width / 2, height / 2 + 80);
  }

  void dibujarScanlines() {
    stroke(0, 0, 0, 55);
    strokeWeight(2);
    for (int y = 0; y < height; y += 5) {
      line(0, y, width, y);
    }
    noStroke();
  }
}
