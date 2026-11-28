# DiciembreFebrero - Santiago Villarroel - Retro Race

## Primera entrega — Propuesta de trabajo (límite: viernes 4 de diciembre)

### De qué trata el juego

**Retro Race** es un juego de carreras arcade con estética retro, inspirado en
**Top Gear**. La pista se ve **recta hacia el horizonte**, con los autos
contrarios delante del jugador. Internamente cada carrera recorre un circuito de
9000 unidades por vuelta, que se ve en el **minimapa** abajo a la derecha: en la
carrera 1 es un **círculo** verde, en la 2 un **cuadrado** desértico más grande y
en la 3 un **hexágono** nevado, el más grande de los tres. La carretera es la
misma en los tres mapas; lo que cambia es el entorno y los detalles sobre el
asfalto (arena en el 2, hielo y nieve en el 3).

**Mecánicas y reglas básicas:**

- El juego consta de **3 carreras de 4 vueltas** cada una. Se gana el campeonato
  al ganar las tres.
- Hay **7 autos**: el jugador, que siempre sale **último (P7)**, y **6 rivales**
  que salen en P1–P6 con huecos distintos. Los rivales se dibujan casi del mismo
  tamaño que el auto del jugador, no como puntos diminutos.
- El auto se mueve con **A** (izquierda), **D** (derecha) y **W** (acelerar). Si
  se suelta W, el auto frena solo. Con **P** se abre el menú de pausa.
- El jugador arranca **despacio (4,5)** y manteniendo W sube hasta **18**. En las
  carreras 1 y 2 los rivales tienen techo de **16,5** (ventaja de 1,5) y en la 3
  suben a **17,4**. Los rivales tienen **su propia velocidad** con oscilación y
  fase distinta, así que se separan y no corren en fila; si el jugador frena,
  ellos siguen corriendo.
- En las carreras 2 y 3, a veces se ponen delante **en el carril del jugador** y
  le quitan velocidad. El bloqueo va en **olas con fase distinta por rival**, así
  que no tapan todos a la vez: cuando aflojan se los puede alcanzar y pasar
  esquivando con A/D. **Ningún choque cambia la distancia**, por lo que nadie se
  teletransporta; las colisiones empujan en los dos sentidos.
- El HUD muestra carrera, vuelta, velocidad y puesto, con avisos `¡GOLPE!` o
  `¡EMPUJÓN!`. El minimapa muestra un punto por auto y una **línea de meta a
  cuadros** arriba; esa misma meta se ve también en la **pista principal** con la
  palabra `META`.
- El menú de pausa tiene cuatro opciones: **Despausa**, **Reiniciar** (la carrera
  actual), **Empezar de nuevo de 0** (vuelve a la carrera 1) y **Salir** (cierra
  el sketch). A/D eligen y W confirma.
- Al terminar cada carrera se muestra el resultado: seguir si se ganó o
  reintentar si se perdió. Al ganar la tercera aparece **Campeón**.
- El código está separado en cuatro pestañas: `RetroRace.pde` (lógica de
  carrera), `Rival.pde` (autos contrarios), `Mapa.pde` (paisaje, detalles y
  minimapa) e `Interfaz.pde` (HUD, menús y pausa).

**Objetivo:** completar las tres carreras antes que los rivales, esquivándolos
con A y D, acelerando con W y usando la pausa cuando se necesite.

### Contenidos y herramientas de la materia que apliqué

El juego está desarrollado en **Processing 4.1.3**, modo Java, una de las
herramientas trabajadas en clase. Apliqué:

- Variables (`int`, `float`, `boolean`, `color`, `PFont`) y **arrays** para los
  6 rivales (`float[]`, `int[]`, `color[]`).
- Condicionales (`if / else`) y bucles (`for`) para las bandas de pista, los
  rivales y las opciones del menú.
- Funciones propias (`iniciarCarrera`, `actualizarCarrera`, `dibujarBanda`,
  `dibujarPista`, `dibujarRivales`, `dibujarMinimapa`, `pausar`, `despausar`,
  `ejecutarPausa`, etc.).
- **Clases y objetos**: `Rival[]`, un objeto `Mapa` por carrera y un objeto
  `Interfaz` para todo lo que se dibuja en pantalla.
- Eventos de teclado `keyPressed()` y `keyReleased()` con variables booleanas
  (`izq`, `der`, `ace`) y máquina de estados (`MENU`, `CORRIENDO`, `PAUSA`,
  `ENTRECARRERA`, `FINAL`), incluido `exit()` para la opción Salir.
- Dibujo 2D: `rect()`, `ellipse()`, `triangle()`, `quad()`, `line()`,
  `beginShape()`/`vertex()`, `fill()`, `stroke()`, `text()` y transformaciones
  `pushMatrix()` / `popMatrix()`.
- Perspectiva estable: `escala(z) = 1/(1 + z*0.012)`, con `yDe()` y `wDe()`
  para altura y ancho de la pista. Sin divisiones por cero.
- Color con `lerp()` para el cielo y el suelo, operador módulo (`%`) para el
  scroll de la pista y `frameCount` para animar los copos de nieve.
- Trigonometría (`cos()`, `sin()`, `TWO_PI`, `HALF_PI`) y recorrido uniforme del
  perímetro para el círculo, el cuadrado y el hexágono del minimapa.
- Ordenamiento simple de los rivales por distancia antes de dibujarlos.
- Funciones matemáticas: `constrain()`, `min()`, `max()`, `abs()`.
- Animación con `setup()` / `draw()` y cálculo de distancia relativa para que un
  rival que da una vuelta vuelva a pasar por detrás.
- Estética retro: `noSmooth()`, fuente monoespaciada y scanlines. Sin imágenes
  ni librerías externas.

### Plan de trabajo para la semana siguiente (desarrollo realizado)

| Día | Tarea |
| --- | --- |
| Lunes 1/12 | Armar el cielo con degradado, sol y montañas, y la pista recta en perspectiva sin saltos. Quitar `arcMode(OPEN)`. |
| Martes 2/12 | Dibujar el auto del jugador y los 6 rivales a tamaño similar; controles A/D/W y colisiones en dos sentidos. |
| Miércoles 3/12 | Implementar avance con ritmo propio, vueltas, puesto, meta en minimapa y en pista, y distancia relativa para las vueltas. |
| Jueves 4/12 | Agregar HUD, 3 carreras de 4 vueltas, pantallas de inicio/resultado/campeón y dificultad progresiva con bloqueo por olas. |
| Viernes 5/12 | Separar `Rival.pde`, ajustar velocidades y carriles, corregir el parpadeo y probar el juego completo. |
| Seguimiento posterior | Crear `Mapa.pde` con los mapas 2 y 3 y detalles en la pista, crear `Interfaz.pde` con el menú de pausa y compilar con **Finished.** sin errores. |
