## Segunda entrega — Trabajo realizado y registro (límite: viernes 11 de diciembre)

> Esta sección se agrega **debajo** de la propuesta, en el mismo documento
> `DiciembreFebrero - Santiago Villarroel - Retro Race`.

### Avances y producto logrado

Construí **Retro Race**, un juego de carreras retro inspirado en Top Gear, en
Processing 4.1.3. El producto es un sketch con cuatro pestañas: `RetroRace.pde`
(lógica principal y de carrera), `Rival.pde` (clase de los autos contrarios),
`Mapa.pde` (clase del entorno y del minimapa) e `Interfaz.pde` (HUD, menús y
pausa). Se ejecuta sin librerías ni imágenes.

Funcionamiento verificado:

- **Vista recta estable** hacia el horizonte, con cielo degradado, sol,
  montañas, asfalto a franjas, cordones rojo/blanco y línea central amarilla.
- **6 autos contrarios**, casi del mismo tamaño que el auto del jugador. El
  jugador arranca siempre **último (P7)** y los bots salen en posiciones P1–P6
  con huecos distintos (320, 275, 230, 185, 140, 95).
- **3 carreras de 4 vueltas** de 9000 unidades cada una (36000 por carrera).
- Cada rival es un **objeto de la clase `Rival`** (`Rival.pde`) que se mueve
  libremente por la carretera (serpentea sin salirse del asfalto) y tiene **su
  propio ritmo**. El jugador llega a **18**; en carreras 1 y 2 los bots tienen
  techo de 16,5 (ventaja de 1,5) y en la carrera 3 suben a 17,4 (ventaja de 0,6).
  Arranca **despacio (4,5)** y va subiendo hasta 18 manteniendo W. Si frena,
  **los rivales siguen corriendo**; si le dan una vuelta, **vuelven a aparecer
  por detrás y lo pasan**.
- **Dificultad por carrera**: en la **carrera 1** los choques por detrás empujan
  al jugador hacia adelante; en la **carrera 2** los bots a veces se ponen
  delante **en su carril** y le quitan velocidad (`vel -= 1.4`); en la
  **carrera 3** son más rápidos (techo 17,4) y hacen lo mismo. El bloqueo va en
  olas y con fase distinta por auto, así que **sí se los puede pasar**
  esquivándolos con A/D cuando aflojan. Ningún choque cambia la distancia, así
  que no hay teletransportes. El HUD muestra `¡GOLPE!` o `¡EMPUJÓN!`.
- Si el jugador choca a un rival por detrás, lo empuja hacia adelante y pierde
  velocidad. El punto celeste del jugador en el minimapa quedó **dentro del
  circuito**, como los puntos de los rivales.
- Controles solo con **A** (izquierda), **D** (derecha), **W** (acelerar) y
  **P** (pausa).
- **Tres mapas distintos con la misma carretera**: el **mapa 1** es el clásico
  (círculo verde y montañas azules), el **mapa 2** es un desierto con minimapa
  **cuadrado y más grande**, mesas rojizas, cactus y **manchas de arena sobre el
  asfalto**, y el **mapa 3** es de nieve, con minimapa **hexagonal** (el más
  grande de los tres), luna, montañas nevadas, copos cayendo y **placas de hielo
  y bancos de nieve en la pista**. En todos, el punto del jugador queda dentro
  del circuito y hay una **línea de meta a cuadros** arriba; esa misma meta se
  dibuja en la **pista principal** con la palabra `META`.
- HUD con carrera, vuelta, velocidad y puesto; pantallas de inicio, resultado y
  **Campeón**; scanlines para el estilo retro. Todo eso lo dibuja la clase
  `Interfaz`.
- **Menú de pausa con `P`**: **Despausa**, **Reiniciar** (la carrera actual),
  **Empezar de nuevo de 0** (vuelve a la carrera 1) y **Salir** (cierra el
  sketch). A/D eligen y W confirma; al pausar se deja de acelerar.

El sketch está en `C:\Users\villa\OneDrive\Documentos\Processing\RetroRace\`,
junto con un `README.md`. Compilado con `processing-java --build` → **Finished.**
sin errores.

### Dificultades que encontré

Yo fui encontrando, una detrás de otra, estas dificultades:

1. **Me pasó que `arcMode(OPEN)` no existe** en Processing 4.1.3 (apareció al probar el
   circuito circular).
2. **Me pasó que la vista se bugeaba y parpadeaba.** La proyección vieja dividía por cero
   cuando el desplazamiento de la pista caía en `z = -12`.
3. **Me pasó que quedaba un hueco abajo.** Cuando el offset se acercaba al tamaño de un
   segmento, la última franja subía y dejaba la parte inferior sin asfalto.
4. **Me pasó que los rivales eran diminutos** (9 píxeles contra 62 del jugador).
5. **Me pasó que los autos se hacían muy adelante.** Al adelantarlos se los recolocaba 320 a
   800 unidades por delante, lo cual no tiene sentido en una carrera.
6. **Me pasó que los autos se tapaban entre sí** porque se dibujaban por capas fijas.
7. **Me pasó que w se perdía al apretar A o D** y los choques se penalizaban en cada frame
   (problemas de la primera versión).
8. **Me pasó que los 6 autos corrían en fila** y no podía alcanzarlos: tenían velocidades
   casi iguales y el jugador partía desde cero.
9. **Me pasó que el minimapa no indicaba dónde estaba la meta.**
10. **Me pasó que los autos iban en carriles fijos** y no se movían libremente.
11. **Me pasó que un choque desde atrás frenaba al jugador** en vez de empujarlo.
12. **Me pasó que los rivales se detenían cuando el jugador frenaba**, porque su velocidad
    se calculaba a partir de la velocidad del jugador.
13. **Me pasó que la meta solo se veía en el minimapa**, no en la carretera principal.
14. **Me pasó que los 6 autos corrían siempre juntos**, con la misma base de velocidad y
    poca separación inicial.
15. **Me pasó que no se podía alcanzar al primero**, que llegaba a 16,8 contra 16,5 del
    jugador.
16. **Me pasó que los autos se salían del asfalto en la distancia**, porque el carril usaba
    un valor fijo en vez del ancho real de la pista.
17. **Me pasó que al dar una vuelta, los rivales no volvían a pasar**: se quedaban a 9000
    unidades delante y desaparecían.
18. **Me pasó que parecía que no había colisión**: el margen de contacto era demasiado chico
    y chocar por detrás no empujaba al rival.
19. **Me pasó que el jugador arrancaba muy rápido**: en medio segundo ya estaba en 19, sin la
    etapa de ganar velocidad poco a poco.
20. **Me pasó que el jugador la tenía demasiado fácil**: su máximo era 19 contra 16,5 de los
    bots y los empujones por detrás le daban demasiada ventaja.
21. **Me pasó que todo el código estaba en un solo archivo**, difícil de leer y de explicar.
22. **Me pasó que el punto celeste del jugador estaba sobre la línea gris** del minimapa y
    parecía estar fuera de la pista.
23. **Me pasó que las carreras 2 y 3 no eran más difíciles**: los bots siempre corrían igual
    y los empujones por detrás ayudaban al jugador.
24. **Me pasó que los bots parecían teletransportarse delante** para chocar: había saltos de
    distancia en los choques y el cambio de carril era instantáneo.
25. **Me pasó que era imposible pasar**: el bloqueo era permanente y además el menú contaba
    qué hacía cada carrera, quitándole diversión.
26. **Me pasó que el paisaje y el minimapa estaban mezclados en el sketch principal**, con
    números y colores repetidos, así que cambiar de mapa era difícil y riesgoso.
27. **Me pasó que faltaban los mapas 2 y 3** y la carretera no tenía detalles propios: los
    tres circuitos se veían iguales.
28. **Me pasó que no había pausa y la interfaz estaba mezclada** con la lógica de carrera:
    no podía detener la partida ni volver al menú sin cerrar la ventana.

### Soluciones que apliqué yo

Así las fui resolviendo, paso a paso:

1. Yo resolví: quitar `arcMode(OPEN)`: el arco abierto ya es el modo por defecto.
2. Yo resolví: cambiar la proyección por `escala(z) = 1 / (1 + z * 0.012)` y hacer que todas
   las bandas tengan `z >= 0`. Ya no hay división por cero.
3. Yo resolví: dibujar siempre una última banda `dibujarBanda(0, off)` que cubre el borde
   inferior de la pantalla.
4. Yo resolví: usar tamaño base 52×78 con factor `0.75 + 0.25 * escala(z)`: los rivales se
   ven casi como el auto del jugador.
5. Yo resolví: eliminar el reciclaje. Cada rival tiene una sola distancia real y corre cerca
   del grupo, sin reaparecer por delante.
6. Yo resolví: ordenar los 6 rivales por distancia con inserción y dibujarlos de lejos a
   cerca.
7. Yo resolví: usar `keyPressed()` / `keyReleased()` con booleanas para las teclas, y un
   contador `golpe = 30` para los choques.
8. Yo resolví: darle a cada rival una velocidad base propia más una oscilación
   `sin(frameCount * 0.006 + i * 1.25)`, escalonar la parrilla y largar rodando
   en 14,5 con velocidad máxima de 16,5.
9. Yo resolví: dibujar en el minimapa una línea radial amarilla a cuadros con la etiqueta
   `META` en la parte superior del círculo.
10. Yo resolví: crear `carrilRival(i)` con dos senos y `constrain(..., -0.85, 0.85)` para que
    serpenteen dentro del asfalto.
11. Yo resolví: diferenciar el choque por detrás (`vel += 1.8`, `dist += 12`, `turbo = 3.5`)
    del de por delante (`vel *= 0.95`), con enfriamientos separados.
12. Yo resolví: calcular `velocidadRival(i)` con una base propia (`16.2 + carrera * 0.02`)
    en vez de usar `vel`, para que sigan corriendo aunque el jugador se detenga.
13. Yo resolví: agregar `dibujarLineaMeta()` en la pista: franja a cuadros de 10x2 con bordes
    amarillos y cartel `META` cuando faltan entre 12 y 1500 unidades.
14. Yo resolví: darle a cada rival una base distinta (`15.2 + carrera * 0.01 + i * 0.32`) con
    dos senos de ritmo y abrir la parrilla a `40 + i * 70` para que se separen.
15. Yo resolví: limitar los bots a `MAX_RIVAL = 16,5` y subir el jugador a
    `MAX_JUGADOR = 19` (2,5 más).
16. Yo resolví: calcular el carril con `carrilX() = width/2 + lane * wDe(z) * 0.82`, para
    que los autos queden siempre dentro del ancho real de la pista.
17. Yo resolví: agregar `relZ()` para cerrar el circuito: la diferencia se reduce al rango
    -CIRC/2…+CIRC/2, así un rival que te dobla entra por abajo y te pasa por
    detrás. Los choques también usan esa distancia relativa.
18. Yo resolví: parrilla P1–P6 para los bots y P7 para el jugador, con el P1 más rápido.
19. Yo resolví: colisión en dos sentidos con margen amplio (`dx < 0.34`, `z` -100 a 100) y
    aviso `¡GOLPE!`: rival por detrás empuja al jugador; jugador por detrás
    empuja al rival (`distRival[i] += 12`) y pierde velocidad (`vel *= 0.86`).
20. Yo resolví: largada lenta en 4,5 con aceleración de 0,055 por frame (sin W baja 0,035),
    para alcanzar a los rivales de a poco y poder ganar.
21. Yo resolví: bajar `MAX_JUGADOR` de 19 a **18** (ventaja de solo 1,5 sobre los 16,5 de los
    bots) y moderar el empujón recibido a `vel += 1.2` con turbo 2.0.
22. Yo resolví: separar los rivales en la clase `Rival` (`Rival.pde`), con sus propios
    métodos para reiniciarse, calcular velocidad y carril, avanzar, empujar y
    dibujarse. El sketch principal quedó más corto y claro.
23. Yo resolví: dibujar el punto del jugador en `radio = mr * 0.90` y tamaño 9, dentro del
    circuito del minimapa y lejos del borde gris.
24. Yo resolví: en carreras 2 y 3, los bots ajustan su velocidad para quedarse apenas
    delante y se ponen en el carril del jugador, con aviso `¡EMPUJÓN!`. En la
    carrera 3 suman 0,8 a la base y tienen techo 17,4.
25. Yo resolví: sacar todos los saltos de `dist` en los choques y limitar el cambio de
    carril a 0,018 por frame y el de velocidad a 0,18 por frame, para que nadie
    se teletransporte y el jugador tenga que esquivarlos para pasar.
26. Yo resolví: hacer el bloqueo intermitente con `bloqueo()` (ola 0–1 con fase por rival),
    dejar un hueco al 90% del carril y sacar del menú la explicación de cada
    carrera. Así se puede ganar y se mantiene la sorpresa.
27. Yo resolví: crear la pestaña **`Mapa.pde`** con la clase `Mapa`. Guarda la forma, el
    centro, el tamaño y los colores de cada entorno, y dibuja el cielo y el
    minimapa. El sketch principal solo llama a sus métodos.
28. Yo resolví: hacer el **mapa 2**: minimapa cuadrado (`caja` 200, `tam` 74) más grande que
    el original, cielo atardecido, sol a la izquierda, mesas y cactus, suelo de
    arena y **manchas de arena sobre el asfalto**. La carretera sigue igual.
29. Yo resolví: hacer el **mapa 3**: minimapa **hexagonal** y el más grande (`caja` 244,
    `tam` 94), paisaje de nieve con luna, estrellas, copos cayendo, montañas
    nevadas y pinos, más **placas de hielo y bancos de nieve en la pista**. El
    método `punto(t, r)` recorre el perímetro de cada forma a velocidad uniforme
    para que los autos no se frenen en las esquinas.
30. Yo resolví: crear la pestaña **`Interfaz.pde`** con la clase `Interfaz` para el HUD, los
    menús y las scanlines, y agregar el estado `PAUSA` con tecla `P`. A/D eligen
    entre **Despausa**, **Reiniciar**, **Empezar de nuevo de 0** y **Salir**, y W
    confirma. `pausar()` apaga `ace` y `ejecutarPausa()` aplica la opción
    elegida. Probé las cuatro, incluido que "Salir" cierra el sketch.

### Cómo fui resolviendo los errores (contado por mí)

1. **Empecé con otra idea y la descarté.** Primero hice *Evasión Urbana*, pero
   cuando me pediste carreras me di cuenta de que no era lo que quería. Borré ese
   sketch y creé `RetroRace` desde cero: pista recta, un rival, tres carreras,
   meta, HUD y pantallas.
2. **La vista se bugeaba y parpadeaba.** La proyección vieja dividía por cero en
   `z = -12`. Cambié la escala por `1 / (1 + z * 0.012)` y dibujé de lejos a
   cerca, con una última banda que tapa el borde inferior. También apareció
   `arcMode(OPEN)`, que no existe en Processing 4.1.3, así que usé `ellipse()` y
   `rect()`.
3. **Los autos se veían chiquitos y se hacían muy adelante.** Los rivales medían
   9 píxeles contra 62 del jugador y los recolocaba 320 a 800 unidades por
   delante. Los dibujé de 52×78, saqué los saltos de distancia y calculé el
   carril según el ancho real de la pista.
4. **No se podía alcanzar al primero y todos corrían juntos.** Les di
   velocidades propias con oscilación y una parrilla más abierta. Bajé mi máximo
   de 19 a 18 para dejar la ventaja en solo 1,5.
5. **Cuando frenaba, ellos bajaban y al dar una vuelta desaparecían.** Les di un
   ritmo independiente y usé distancia relativa entre `-CIRC/2` y `+CIRC/2` para
   que quien me dobla vuelva a entrar por abajo y me pase por detrás.
6. **La meta solo estaba en el minimapa.** La puse también en la pista principal
   con cuadros y la palabra `META`, y moví mi punto celeste a `radio * 0.90` para
   que no pareciera fuera del circuito.
7. **Las colisiones no se sentían.** Amplié el margen a `dx < 0.34` y `z` entre
   -100 y 100, e hice el choque bidireccional sin mover la distancia de golpe.
8. **Arrancaba demasiado rápido y era muy fácil.** Arranqué en 4,5 con
   aceleración gradual y moderé los empujones con turbo limitado.
9. **Todo estaba en un solo archivo.** Separé los rivales en `Rival.pde`, el
   entorno en `Mapa.pde` y la interfaz en `Interfaz.pde`. El sketch principal
   quedó solo con la lógica de carrera.
10. **El bloqueo era permanente.** Lo convertí en olas con fase distinta por
    rival y dejé el carril al 90% para poder esquivarlos cuando aflojan. También
    saqué del menú la explicación de cada carrera.
11. **Los mapas se veían iguales.** Con `Mapa.pde` hice el 2 cuadrado y desértico
    con arena en la pista, y el 3 hexagonal, más grande y nevado con hielo.
    La carretera quedó igual en los tres.
12. **No había forma de pausar.** Agregué `P` y las cuatro opciones del menú.
    Probé cada una, incluso que **Salir cierra el sketch**, y compilé con
    **Finished.** sin errores.

El detalle completo de cada cambio y cada error está en el PDF numerado
**`... - Explicacion del codigo - v17.pdf`** (la última versión es la de mayor
número; es un documento aparte de la propuesta).

### Archivos adjuntos

- `RetroRace.pde` — lógica principal del juego.
- `Rival.pde` — clase de los 6 autos contrarios.
- `Mapa.pde` — clase de los tres mapas (paisaje, detalles y minimapa).
- `Interfaz.pde` — clase del HUD, los menús y el menú de pausa.
- `README.md` — documentación de uso.
- `RetroRace.zip` — carpeta comprimida para Classroom.
