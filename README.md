# RetroRace

Juego retro de carreras hecho en **Processing 4.1.3** (modo Java). Proyecto individual de **Santiago Villarroel**.

## Cómo jugar

- **W**: acelerar.
- **A** / D**: mover el auto a izquierda y derecha.
- **P**: pausar / despausar.
- **O**: Explicación del juego.
- En el menú de pausa: **A / D** para elegir y **W** para confirmar:
  - Despausa
  - Reiniciar
  - Empezar de nuevo de 0
  - Salir

El jugador corre siempre como **P7** contra 6 rivales (**P1–P6**). Se disputan **3 carreras de 4 vueltas** cada una.

## Mapas

1. Circuito verde.
2. Circuito cuadrado del desierto, con arena.
3. Circuito hexagonal nevado, más grande, con hielo.

La pista se mantiene igual en los tres mapas; cambia el entorno visual.

## Estructura del sketch

El sketch está en `RetroRace/` y tiene cuatro pestañas:

| Archivo | Contenido |
|---|---|
| `RetroRace.pde` | Estados del juego, física del jugador, carreras, vueltas y clasificación. |
| `Rival.pde` | Clase de los rivales, velocidades y bloqueo intermitente. |
| `Mapa.pde` | Paisajes, detalles y minimapa de cada circuito. |
| `Interfaz.pde` | HUD, menús, scanlines y menú de pausa. |

Para abrirlo: **Processing → Archivo → Abrir → carpeta `RetroRace`**, y después **Ejecutar**.

## Documentación

La carpeta `documentacion/` incluye:

- `01_Propuesta_Para_GoogleDocs.md` y la propuesta en PDF/DOCX.
- `02_TrabajoRealizado_Para_GoogleDocs.md` y el trabajo realizado en PDF/DOCX (relato en primera persona: avances, dificultades y soluciones).
- `03_Explicacion_del_codigo.md` y su PDF (detalle técnico, constantes y errores corregidos).
- `INSTRUCCIONES_ENTREGA.md`.
- Capturas de pantalla de las versiones del juego.
- `RetroRace.zip` con el juego terminado.
- Los scripts `hacer_pdf.py` y `generar_docx.py` usados para generar los entregables.

La versión final de la documentación es la **v17**.
