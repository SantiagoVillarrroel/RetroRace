# Retro Race — Explicación del código, cambios y errores resueltos

Archivos: `RetroRace.pde` (lógica principal, pista y llamadas al dibujo),
`Rival.pde` (clase de los autos contrarios), `Mapa.pde` (clase del entorno y del
minimapa) e `Interfaz.pde` (HUD, menús y pausa), en Processing 4.1.3, modo Java.
Este documento tiene
tres partes: **cómo funciona el juego final**, **todos los cambios que se
hicieron** desde la primera versión y **cada error encontrado con su solución**.

---

# Parte 1 — El juego final, explicado paso a paso

## 1. Idea general

La pantalla muestra una carretera **recta hacia el horizonte**, como Top Gear,
con 6 autos contrarios delante. Internamente la carrera recorre un circuito de
9000 unidades por vuelta, y ese circuito se ve en el **minimapa** abajo a la
derecha: en la carrera 1 es un **círculo** verde, en la 2 un **cuadrado** sobre
arena y en la 3 un **hexágono** nevado, cada vez más grande. La carretera en sí
es la misma en los tres mapas; lo que cambia es el entorno y los detalles sobre
el asfalto (arena en el 2, hielo en el 3).
Se juegan 3 carreras de 4 vueltas. Controles: **A** y **D** mueven el auto,
**W** acelera y **P** abre el menú de pausa (Despausa, Reiniciar, Empezar de
nuevo de 0 y Salir).

## 2. Constantes

```java
final int TOTAL_CARRERAS = 3;
final int VUELTAS = 4;
final int RIVALES = 6;
final float CIRC = 9000;
final float MAX_JUGADOR = 18.0;   // solo 1,5 más que el techo de los bots
final float MAX_RIVAL = 16.5;     // techo en carreras 1 y 2
final float MAX_RIVAL_C3 = 17.4;  // techo en la carrera 3
final float BONO_C3 = 0.8;        // base extra en la carrera 3
final float HORIZONTE = 200;
final float SEG = 70;
final int N_SEG = 16;
```

`CIRC` es el largo de una vuelta (4 × 9000 = 36000 unidades por carrera, bastante
más larga que las versiones anteriores). `SEG` es el alto de cada franja de
pista y `N_SEG` cuántas franjas se dibujan. El jugador llega a 18 y los bots a
16,5 en las carreras 1 y 2: la ventaja es de **1,5**. En la carrera 3 los bots
suben a **17,4** y la ventaja se reduce a solo **0,6**.

## 3. Variables y objetos

```java
float vel, dist, xJugador;
Rival[] rivales = new Rival[RIVALES];   // objetos de la clase Rival
Mapa mapa;                              // entorno + minimapa de la carrera
color[] colores = new color[RIVALES];
int[] orden = new int[RIVALES];
```

`dist` es la distancia acumulada del jugador. Antes había tres arrays paralelos
(`distRival`, `velRival`, `xRival`) con los datos de los bots; ahora cada bot es
un **objeto `Rival`** que guarda su distancia, velocidad, carril, color y su
propio enfriamiento de choque. Eso deja el sketch principal más corto y se lee
mejor: lo del rival está en la pestaña `Rival.pde`. No hay una segunda distancia
"falsa": lo que se usa para dibujar es lo mismo que se usa para ganar. `orden`
se usa para dibujar los autos de lejos a cerca.

## 4. `setup()`

Ventana de 900×700, `noSmooth()` para el look pixelado, fuente Courier New,
`textAlign(CENTER, CENTER)` y `rectMode(CENTER)`. Después se cargan los 6 colores
y se crea cada auto con `rivales[i] = new Rival(i, colores[i])`. Los colores se
asignan acá y no en la declaración global porque el preprocesador de Processing
no acepta `color()` fuera de una función. Al final se crea
`mapa = new Mapa(carrera)`, que define paisaje y minimapa.

## 5. `draw()`

Orden fijo, importante porque en Processing lo último dibujado queda encima:

1. `background()` y, si el estado es `CORRIENDO`, `actualizarCarrera()`.
2. `dibujarCielo()`, `dibujarPista()`.
3. `dibujarRivales()` y `dibujarJugador()`.
4. `dibujarHUD()` y `dibujarMinimapa()`.
5. Pantalla según estado (menú, resultado o campeón).
6. `dibujarScanlines()` al final, por encima de todo.

## 6. `iniciarCarrera()`

```java
vel = 4.5;    // largada lenta: vas ganando velocidad con W
mapa = new Mapa(carrera);   // el mapa cambia con la carrera
// Parrilla: el jugador siempre sale último (P7).
for (int i = 0; i < RIVALES; i++) {
  rivales[i].reiniciar(320 - i * 45, dist, vel);   // 320, 275, 230, 185, 140, 95
}

// Esto vive en Rival.pde, dentro de la clase Rival:
float bloqueo() {
  if (carrera < 2) return 0;
  float onda = sin(frameCount * 0.018 + id * 1.7);
  return constrain((onda - 0.15) * 2.2, 0, 1);   // 0 = sueltan, 1 = tapan
}

float velocidadObjetivo(float distJugador, float velJugador) {
  float base = 14.6 + (RIVALES - 1 - id) * 0.28;   // P1 es el más rápido
  float tope = topeVelocidad();                    // 16,5 o 17,4 en C3
  if (carrera == 3) base += BONO_C3;               // +0,8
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
```

El jugador arranca en 0 y los bots en 320, 275, 230, 185, 140 y 95: **el
jugador siempre sale último (P7)** y cada bot ocupa una posición distinta.
Cada objeto `Rival` calcula su propia velocidad base con dos senos de ritmo: en
carreras 1 y 2 el techo es 16,5 y en la 3 sube a 17,4. El jugador llega a **18**.
En carreras 2 y 3 el bloqueo **no es constante**: `bloqueo()` es una ola con fase
distinta por auto (0 = sueltan, 1 = tapan). Cuando sube, el bot ajusta su ritmo
para quedarse apenas por delante y se acerca a tu carril, pero solo al 90% para
dejar un hueco. Cuando baja, vuelve a su ritmo y a su serpenteo: **ahí podés
pasarlo**. `actualizar()` sigue limitando el cambio a 0,018 por frame en el
carril y 0,18 en la velocidad, así que no hay teletransportes. La largada sigue
siendo lenta (4,5) y manteniendo W vas subiendo hasta 18.

## 7. `actualizarCarrera()`

- A/D cambian `xJugador` en ±0.022, limitado entre -0.9 y 0.9 con `constrain()`.
- W suma **0.055** a `vel` (antes sumaba 0,15): salís a 4,5 y tardás unos 4
  segundos en llegar a **18**, el límite del jugador (solo 1,5 más que el techo
  de 16,5 de los bots). Sin W se resta solo 0,035, así que el auto baja suavemente.
- `dist += vel`. Cada objeto llama a `r.actualizar(dist, vel)`: recibe la
  distancia y velocidad del jugador, acerca su carril y su velocidad a los
  objetivos **con un límite por frame** y suma `r.dist += r.vel`. Por eso siguen
  avanzando aunque el jugador esté detenido, y nunca cambian de golpe.
- Para saber si un auto está delante o detrás se usa `relZ(dRival, dJugador)`:
  la diferencia de distancias **dentro de la vuelta**, limitada a
  `-CIRC/2 … +CIRC/2`. Así, si un rival te da una vuelta, su `z` pasa a ser
  negativo y **vuelve a aparecer por atrás para pasarte otra vez**, en vez de
  quedarse a 9000 unidades delante sin verse.
- **Colisión con margen ancho**: se detecta si `dx < 0.34` (antes 0,28) y con
  `z` entre -100 y 100 (antes -80/60), para que los choques sí se sientan.
- **Ningún contacto cambia `dist`**: antes había saltos de +12 y -8 que hacían
  parecer que un auto aparecía de golpe delante. Ahora solo cambia la velocidad.
- **Un rival te choca desde atrás** (`z` entre -100 y 0), con 30 frames de
  enfriamiento (`empuje`):
  - **Carrera 1**: `vel += 1.2` y `turbo = 2.0`. Te empuja hacia adelante.
  - **Carreras 2 y 3**: `vel -= 1.4`, sin turbo. Te quita velocidad para no
    dejarte pasar. El HUD muestra **`¡EMPUJÓN!`**.
- **Vos lo chocás por detrás** (`z` entre 0 y 100): `r.empujar()` ahora solo
  suma 0,6 a la velocidad del bot (sin tocar su distancia) y activa su
  enfriamiento; vos perdés `vel *= 0.86`. Para pasarlo tenés que moverte de
  carril: cuando su ola de bloqueo baja, él vuelve a su línea y te deja hueco.
- En cualquier contacto se enciende un aviso en el HUD durante 20 frames
  (`choqueFlash`), con el texto que corresponda (`golpeTexto`).
- Al llegar a `VUELTAS * CIRC` se compara distancias totales. Si gana el jugador
  se pasa de carrera; si es la tercera, aparece **Campeón**.

## 8. Proyección sin errores

```java
float escala(float z)   { return 1.0 / (1.0 + z * 0.012); }
float yDe(float z)      { return HORIZONTE + (height - HORIZONTE) * escala(z); }
float wDe(float z)      { return 40 + 330 * escala(z); }
float carrilX(float lane, float z) {
  return width / 2 + lane * wDe(z) * 0.82;
}
```

`z` es la distancia desde la cámara. Esta fórmula **nunca divide por cero**:
en `z = 0` da 1 y cuando `z` crece la escala baja suavemente hacia 0. Así la
pista se angosta hacia el horizonte sin saltos ni parpadeos. El carril ahora es
una **fracción del ancho real de la pista** (`wDe(z) * 0.82`), no un valor fijo:
con `lane` entre -0.85 y 0.85 el auto siempre queda dentro del asfalto, incluso
lejos, en el horizonte.

## 9. `dibujarBanda()` y `dibujarPista()`

`dibujarBanda(zCerca, zLejano)` pinta una franja completa: suelo, dos cordones
rojo/blanco, asfalto gris y línea central amarilla. El suelo lo decide el mapa
(`mapa.suelo(claro)`: verde en el 1, arena en el 2, blanco en el 3), pero **los
cordones y el asfalto son iguales en todos** (`mapa.borde()` y `mapa.asfalto()`
devuelven los mismos colores): la carretera no cambia. El color se elige con
`int((zCerca + zLejano) * 0.5 / SEG) % 2`, así las franjas se alternan solas
mientras el auto avanza. Al final de cada franja se llama a
`mapa.dibujarDetalles(zCerca, zLejano)`: el mapa 2 deja manchas de arena y el 3
placas de hielo y bancos de nieve sobre/bordeando el asfalto. Como se dibujan con
la `z` de la banda, los detalles **se desplazan con la pista**.

`dibujarPista()` dibuja las bandas **de lejos a cerca**:

```java
float off = dist % SEG;
for (int j = N_SEG; j >= 1; j--) {
  dibujarBanda((j - 1) * SEG + off, j * SEG + off);
}
dibujarBanda(0, off);
```

Todas las bandas tienen `z >= 0`. La última banda (`0` a `off`) tapa siempre el
borde inferior, que antes quedaba descubierto y causaba parpadeos.

Después de las bandas se llama a `dibujarLineaMeta()`:

```java
float z = CIRC - (dist % CIRC);   // distancia hasta la próxima meta
if (z < 12 || z > 1500) return;   // solo se dibuja si está a la vista
```

Con ese `z` se pinta una franja a cuadros blancos y negros de 10 columnas x 2
filas sobre el asfalto, con bordes amarillos y la palabra `META`. Es **la misma
meta del minimapa**, pero vista desde la carretera: aparece una vez por vuelta
cuando te acercás a cruzarla.

## 10. `dibujarRivales()` — autos grandes y ordenados

Primero se calcula `zR[i] = relZ(rivales[i].dist, dist)` para cada rival y se
ordenan los índices de **mayor z a menor z**: los autos lejanos se dibujan
primero y los cercanos (o los que vienen por detrás con `z` negativo) al final.
Luego el sketch principal solo llama a:

```java
rivales[i].dibujar(z);   // la clase Rival se encarga de dibujarse
```

y dentro de `Rival.pde` está el detalle:

```java
float zDraw = max(z, -40);           // entra desde abajo si viene por detrás
float f = 0.75 + 0.25 * escala(zDraw);
float px = carrilX(x, zDraw);
float py = yDe(zDraw) - 10 * f;
dibujarAutoChico(px, py, f, col);
```

Un `z` negativo significa que el auto **te está pasando por detrás** después de
dar una vuelta: entra por abajo de la pantalla y sigue hacia adelante. Se limita
a -40 para que la proyección no se haga enorme. `dibujarAutoChico()` dibuja
52×78 píxeles por `f`, contra 62×94 del jugador, así que se ven casi del mismo
tamaño.

## 11. HUD, minimapa, pantallas y teclado

- HUD: carrera, vuelta `int(dist / CIRC) + 1`, velocidad `vel * 10` y puesto
  (contando rivales con más distancia).
- Minimapa: lo dibuja `Mapa.dibujarMinimapa(rivales, dist)`. El campo `forma`
  elige entre `FORMA_CIRCULO` (carrera 1, `caja` 155 y `tam` 58),
  `FORMA_CUADRADO` (carrera 2, `caja` 200 y `tam` 74) y `FORMA_HEXAGONO`
  (carrera 3, `caja` 244 y `tam` 94: **el más grande**). El método `punto(t, r)`
  convierte el avance dentro de la vuelta (`(dist % CIRC) / CIRC`) en
  coordenadas: `cos()`/`sin()` para el círculo, los 4 lados para el cuadrado y
  los 6 lados para el hexágono, siempre a velocidad uniforme y empezando arriba
  al medio. El punto cian del jugador va a `tam * 0.90`, dentro del circuito, y
  los de los rivales entre `tam * 0.82` y `tam * 0.97`. Arriba se dibuja la
  **línea de meta a cuadros** y la palabra `META`, igual que en la pista
  principal con `dibujarLineaMeta()`.
- `Mapa.pde` guarda los colores del cielo, el sol/luna, las montañas/mesas/pinos
  y el suelo, además del centro, tamaño y forma del minimapa. El mapa 2 usa cielo
  atardecido, sol grande a la izquierda, **mesas rojizas y cactus** en vez de las
  montañas azules del mapa 1. El mapa 3 usa cielo nocturno, **luna, estrellas,
  copos de nieve cayendo, montañas nevadas y pinos blancos**.
- Todo lo anterior lo dibuja la clase `Interfaz` (`Interfaz.pde`): el HUD, el
  menú inicial, la pausa, el resultado, el campeón y las scanlines CRT. El sketch
  principal solo llama a `ui.dibujarHUD()`, `ui.dibujarMenu()`,
  `ui.dibujarPausa()`, etc.
- **Pausa**: con `P` se pasa entre `CORRIENDO` y `PAUSA`. `pausar()` guarda la
  opción en 0, apaga `ace` y muestra cuatro opciones: **Despausa**, **Reiniciar**
  (vuelve a empezar la carrera actual), **Empezar de nuevo de 0** (pone
  `carrera = 1` y reinicia) y **Salir** (`exit()`). En la pausa, A/D recorren las
  opciones con `ui.mover()` y W llama a `ejecutarPausa()`.
- `keyPressed()` / `keyReleased()` mantienen tres booleanas (`izq`, `der`,
  `ace`) para acelerar y mover al mismo tiempo, y para cambiar de estado con W.

---

# Parte 2 — Historial de cambios (todas las versiones)

| Versión | Lo que pediste | Cambio que hice |
| --- | --- | --- |
| 0 | "Un juego básico de autos" | **Evasión Urbana**: esquivar tráfico con A/D. Se descartó porque pediste carreras. |
| 1 | "Retro, solo A/D y W, ganar carreras" | **Retro Race v1**: pista recta, 1 rival, 3 carreras, meta, HUD y pantallas. |
| 2 | "Más autos, carrera más larga y minimapa circular" | **v2**: circuito circular completo, 5 autos, 3 vueltas, minimapa con los autos. |
| 3 | "Vuelve la vista recta tipo Top Gear, el mapa circular" | **v3**: carretera en perspectiva, sol y montañas, 4 rivales, minimapa circular. |
| 4 | "Se bugea, autos chiquitos, no se hagan tan adelante" | **v4**: proyección segura, 6 rivales del tamaño del tuyo, sin reciclaje, 4 vueltas de 9000. |
| 5 | "Velocidades distintas, no en fila, y línea de meta en el mapa" | **v5**: velocidades propias con oscilación, largada rodando y meta marcada en el minimapa. |
| 6 | "Autos moviéndose libremente, mi misma velocidad y empujón desde atrás" | **v6**: carriles animados dentro de la pista, velocidad igual a la del jugador y turbo al ser chocado por detrás. |
| 7 | "Si yo freno, ellos siguen; quiero ver la meta en la pista principal" | **v7**: velocidad propia de los rivales (independiente de la tuya) y línea de meta a cuadros dibujada también en la carretera. |
| 8 | "Que no anden todos juntos" | **v8**: base de velocidad distinta por rival (15,2–16,8) y parrilla más abierta (40 + i*70) para que se separen durante la carrera. |
| 9 | "Alcanzar al líder, no salirse de la pista, que me den una vuelta y arrancar último" | **v9**: jugador a 19 contra 16,5 de los bots, carriles según el ancho real, posiciones relativas con vuelta dada y parrilla P1–P6 con el jugador P7. |
| 10 | "Colisión en los dos sentidos y arrancar despacio" | **v10**: choques bidireccionales con aviso `¡GOLPE!` y largada lenta a 4,5 con aceleración gradual. |
| 11 | "Separar el código en otra clase y que no sea tan fácil" | **v11**: pestaña `Rival.pde` con la clase de los bots y ventaja del jugador bajada de 2,5 a 1,5 (máximo 18 vs 16,5), con empujones más moderados. |
| 12 | "Mi punto celeste sobre la línea gris y carreras 2 y 3 más difíciles" | **v12**: punto del jugador dentro del circuito del minimapa, carrera 2 con rivales que buscan tu carril y te empujan para atrás, carrera 3 con base +0,8 y techo 17,4 haciendo lo mismo. |
| 13 | "Se hacen tp delante para chocarte, tienen que taparte sin teletransporte" | **v13**: se sacaron todos los saltos de distancia, el carril y la velocidad se acercan con límite por frame y los bots se quedan delante en tu línea para que tengas que esquivarlos. |
| 14 | "No los puedo pasar nunca y sacá lo del menú" | **v14**: bloqueo por olas y con fase distinta por rival (no siempre), hueco al 90% del carril y se quitó del menú la explicación de cada carrera. |
| 15 | "Crea otra clase de mapas; el 2 cuadrado, más grande y con otro paisaje, la carretera igual" | **v15**: pestaña `Mapa.pde`, mapa 2 desértico con minimapa cuadrado y más grande; mapa 1 queda igual y el 3 sigue pendiente. |
| 16 | "Ahora el mapa 3: único, más grande, de nieve, con forma diferente y detalles en la pista; arena en el 2" | **v16**: mapa 3 hexagonal y el más grande, paisaje nevado con luna y copos, placas de hielo y bancos de nieve; arena sobre el asfalto en el mapa 2. |
| 17 | "Hacé otra clase para que se vea mejor el código y un menú de pausa con Despausa, Reiniciar, Empezar de nuevo de 0 y Salir" | **v17 (final)**: pestaña `Interfaz.pde` con HUD, menús y scanlines; estado `PAUSA` con `P`, navegación A/D y confirmación W para las cuatro opciones. |

## Cambio 0 → 1

Se borró el proyecto de esquivar autos (`EvasionUrbana.pde`) y se creó un sketch
nuevo `RetroRace.pde`. Se pasó de "esquivar" a "correr": distancia recorrida,
meta, rival y contador de carreras. Se mantuvieron solo tres teclas.

## Cambio 1 → 2

La pista recta se transformó en un anillo. Cada auto pasó a tener **ángulo +
radio** en vez de una sola coordenada X. Se calcularon con `cos()` y `sin()`;
los autos se rotaron con `pushMatrix()`, `translate()` y `rotate()`. Se agregaron
4 rivales, contador de vueltas con giro acumulado y el minimapa circular.

## Cambio 2 → 3

Como querías la vista recta, se volvió a una carretera hacia el horizonte con
cielo degradado (`lerp()`), sol, montañas y franjas de asfalto. La lógica sigue
siendo un circuito: la posición en el mapa sale de `dist % CIRC`. Se mantuvo el
minimapa circular y se bajó a 4 rivales.

## Cambio 3 → 4

Se corrigió el parpadeo de la pista, se agrandaron los rivales hasta que se
vean como tu auto, se eliminó el reciclaje que los mandaba 800 unidades por
delante, se subió a 6 rivales y se alargó la carrera a 4 vueltas de 9000.

## Cambio 4 → 5

Los 6 rivales tenían velocidades casi idénticas (13,74–13,83) y salían con
separaciones regulares, así que corrían como una fila y eran difíciles de
alcanzar. Ahora:

- Cada rival tiene una velocidad base distinta y una oscilación con fase propia
  (`velocidadRival(i)`), por lo que se separan y se van pasando entre ellos.
- La largada es rodando (`vel = 14.5`) y el jugador puede llegar a 16,5: se
  puede alcanzar a cualquiera sin que se escape en los primeros segundos.
- La parrilla de salida es escalonada (45, 100, 155, 210, 265, 320).
- El minimapa tiene una línea de meta a cuadros arriba del círculo con la
  palabra `META`, para ver cuándo se cruza.

## Cambio 5 → 6

Los autos iban en carriles fijos, corrían a velocidades propias y un choque
te frenaba. Pediste que se muevan libremente por la carretera, que vayan a tu
misma velocidad y que un golpe desde atrás te impulse hacia adelante:

- `carrilRival(i)` suma dos senos de frecuencias distintas y limita el resultado
  entre -0.85 y 0.85: los rivales serpentean pero nunca se salen del asfalto.
- `velocidadRival(i)` ahora devuelve `vel * (0.97 + 0.06 * sin(...))`: corren a
  tu velocidad, con una oscilación mínima para que no queden clavados.
- Choque desde atrás: `vel += 1.8`, `turbo = 3.5` y `dist += 12`, con 30 frames
  de enfriamiento. El turbo eleva el límite de velocidad y se apaga solo.
- Choque por delante: solo `vel *= 0.95`, nunca marcha atrás.
- La parrilla se achicó a 45 + i * 40 para que el grupo corra junto.

## Cambio 6 → 7

Pediste dos cosas: que si vos te detenés los rivales **sigan corriendo**, y que
la meta del minimapa también se vea en la **pista principal**.

- `velocidadRival(i)` ya no usa `vel` (la velocidad del jugador). Ahora calcula
  una base propia (`16.2 + carrera * 0.02`) con una oscilación chica. Si el
  jugador suelta W y `vel` baja a 0, los rivales siguen avanzando igual.
- Se agregó `dibujarLineaMeta()`, que se llama al final de `dibujarPista()`.
  Calcula `z = CIRC - (dist % CIRC)`, o sea lo que falta para la próxima meta,
  y si está entre 12 y 1500 unidades dibuja una franja a cuadros blancos y
  negros sobre el asfalto, con bordes amarillos y la palabra `META`.
- Es la misma meta del minimapa: al pasar por encima de la franja en la vista
  principal, el punto cian del minimapa pasa por la línea amarilla de arriba.

## Cambio 7 → 8

Pediste que **no anden todos juntos**. En v7 los 6 rivales tenían la misma base
(16,2) y salían con 40 unidades de diferencia, así que el grupo se mantenía
compacto. Ahora:

- `velocidadRival(i)` tiene una base distinta por auto: `15.2 + carrera * 0.01 +
  i * 0.32`, o sea de 15,2 a 16,8.
- A esa base se le suma un ritmo con dos senos (`0.75 * sin(...)` y
  `0.25 * sin(...)`), así que cada uno acelera y frena en momentos distintos.
- La parrilla se abrió a `40 + i * 70` (40, 110, 180, 250, 320, 390).

Con esas diferencias los autos se van estirando a lo largo de la vuelta y se
ven separados en la pista y en el minimapa, pero el más rápido (16,8) podía
seguir escapándose del jugador (16,5). Por eso en v9 se cambió el techo.

## Cambio 8 → 9

Pediste cuatro cosas y quedaron así:

1. **Alcanzar al primero**: los rivales ya no pasan de **16,5** (`MAX_RIVAL`) y
   el jugador llega a **19** (`MAX_JUGADOR`), o sea 2,5 más. El líder sigue yendo
   a la misma velocidad máxima que antes tenía el jugador, pero ahora vos podés
   alcanzarlo.
2. **No salirse de la carretera**: `carrilX()` ya no usa un valor fijo de 260;
   usa `wDe(z) * 0.82`, o sea un porcentaje del ancho real de la pista en cada
   distancia. Con `lane` limitado a ±0.85, los autos quedan siempre sobre el
   asfalto, incluso en el horizonte.
3. **Que te den una vuelta y te pasen por atrás**: se agregó `relZ()`, que
   devuelve la diferencia de distancias **dentro de la vuelta** (-4500 a +4500).
   Cuando un rival te saca una vuelta, su `z` se vuelve negativo: aparece por
   abajo de la pantalla y te pasa otra vez. Antes se quedaba a 9000 unidades y
   desaparecía sin volver. Los choques también usan `relZ()`, así que el empujón
   por detrás funciona también con autos que te están doblando.
4. **Posiciones de carrera**: el jugador arranca siempre en **P7** (distancia 0)
   y los bots salen en **P1–P6** con huecos distintos (320, 275, 230, 185, 140,
   95). El P1 es el más rápido y los demás bajan de base, así que las posiciones
   cambian durante la carrera. El menú avisa que arrancás último.

## Cambio 9 → 10

Pediste volver a poner las colisiones y arrancar despacio:

- Volvieron los choques, ahora **en los dos sentidos**. Si un rival te choca por
  detrás, te empuja (`dist += 12`, `vel += 1.8`, turbo). Si vos lo chocás por
  detrás, al rival lo mandás hacia adelante (`distRival[i] += 12`) y **vos perdés
  velocidad** (`vel *= 0.86`).
- Se agrandó el margen de contacto: `dx < 0.34` (antes 0,28) y `z` de -100 a 100
  (antes -80 a 60). Por eso antes parecía que no había colisión.
- Se agregó `choqueFlash = 20`, que muestra **¡GOLPE!** en el HUD para que se vea
  que hubo contacto.
- La largada pasó de 14,5 a **4,5** y la aceleración con W de 0,15 a **0.055**
  por frame. Al principio vas más lento que los bots; en unos 4 segundos llegás
  a 19 y entonces los vas alcanzando poco a poco hasta poder ganar.

## Cambio 10 → 11

Pediste dos cosas al ver el juego:

1. **Separar el código**: todo lo de los rivales pasó a una clase `Rival` en la
   pestaña **`Rival.pde`**. Cada auto es un objeto con su distancia, velocidad,
   carril, color y enfriamiento de choque; tiene sus propios métodos
   (`reiniciar()`, `velocidad()`, `carril()`, `actualizar()`, `empujar()`,
   `puedeSerChocado()` y `dibujar()`). `carril()` y `actualizar()` reciben la
   distancia del jugador para saber cuándo viene por detrás y buscar su carril.
   En `RetroRace.pde` quedaron los arrays desaparecidos y el código principal es
   más corto y fácil de leer.
2. **Que no sea tan fácil**: `MAX_JUGADOR` bajó de **19 a 18**. Como los bots
   siguen con techo de 16,5, la ventaja pasó de **2,5 a solo 1,5**. También se
   moderó el empujón que recibís (`vel += 1.2`, turbo 2.0, antes 1.8 y 3.5),
   para que los choques no te den una ventaja excesiva.

## Cambio 11 → 12

Pediste tres ajustes al ver el juego:

1. **El punto celeste del minimapa**: estaba dibujado en `radio = mr`, encima del
   borde gris del círculo, así que parecía estar fuera de la pista. Ahora usa
   `radio = mr * 0.90` y mide 9 píxeles, dentro del circuito y parecido a los
   puntos de los rivales.
2. **Carrera 2 más difícil**: los bots van a buscar tu carril cuando están entre
   -160 y 0 unidades por detrás (`carril()` mezcla su carril con `xJugador` un
   80%). Al chocarte desde atrás ya no te empujan hacia adelante: te quitan 1,4
   de velocidad y 8 unidades de distancia (`¡EMPUJÓN!` en el HUD), para que te
   pasen y ganen ellos.
3. **Carrera 3 más difícil aún**: `velocidad()` suma `BONO_C3 = 0.8` a la base y
   eleva el techo a `MAX_RIVAL_C3 = 17,4` (contra 18 del jugador, ventaja de solo
   0,6). Además hacen lo mismo que en la carrera 2: te buscan y te empujan para
   atrás. En esa versión el menú avisaba de las tres dificultades (se sacó en v14).

## Cambio 12 → 13

Corregí lo que viste en la segunda carrera (y que iba a pasar en la tercera):

1. **No más "teletransportes"**: saqué todos los cambios directos de `dist` en
   los choques (el `+12` del jugador y el `-8` en carreras 2/3). Ahora los
   empujones solo cambian velocidad, con `turbo` o con `vel -= 1.4`, pero la
   posición nunca salta.
2. **Tampoco saltos laterales**: antes `carril()` mezclaba de golpe el carril del
   bot con el tuyo un 80%. Ahora `carrilObjetivo()` marca a dónde quiere ir y
   `actualizar()` mueve `x` como máximo **0,018 por frame**. Se ve como un auto
   que te corta, no como uno que aparece encima tuyo.
3. **Bloquear, no chocar por arte de magia**: en carreras 2 y 3, si el bot está
   entre -120 y 300 unidades de vos, ajusta su velocidad para **quedarse apenas
   por delante** (`velJugador + 0,45` si viene por detrás, `+0,10` si ya va
   delante, siempre dentro de su techo) y se pone en **tu carril**. Vos tenés que
   esquivarlo con A/D para pasarlo. Si lo chocás por detrás, él acelera 0,6 y vos
   perdés velocidad, sin saltos de distancia.
4. En esa versión el menú decía `C2: te tapan y quitan vel. · C3: más rápidos y te tapan` (se sacó en v14 para no arruinar la diversión).

## Cambio 13 → 14

Pediste que se pueda ganar sin que desaparezca el bloqueo, y que el menú no
cuenta cada carrera:

- **Bloqueo intermitente**: `bloqueo()` devuelve una ola entre 0 y 1 con fase
  distinta por rival (`sin(frameCount * 0.018 + id * 1.7)`). Cuando está alta el
  bot se adelanta y se pone en tu carril; cuando baja vuelve a su ritmo propio y
  a su serpenteo. No todos tapan al mismo tiempo, así que siempre hay una
  oportunidad.
- **Hueco para pasar**: el carril objetivo se mezcla con el tuyo como máximo al
  **90%** (`b * 0.9`) en vez de al 100%, y la velocidad de bloqueo se interpola
  (`lerp`) con la velocidad normal según la ola. Con tu máximo de 18 contra 16,5
  (o 17,4 en la carrera 3) podés cerrar la distancia en los tramos en que el bot
  no está tapando y pasarlo esquivando.
- **Menú limpio**: saqué la línea que decía qué hacía cada carrera, para que
  descubras la dificultad jugando. El menú solo muestra controles, carreras,
  vueltas, que arrancás último/despacio y la tecla para arrancar.

## Cambio 14 → 15

Pediste una clase de mapas y cambiar el mapa 2 primero:

1. **Pestaña nueva `Mapa.pde`**: la clase `Mapa` guarda el centro, el tamaño, la
   forma del minimapa y todos los colores del entorno. Cada carrera crea su
   objeto con `mapa = new Mapa(carrera)` (en `setup()` y en `iniciarCarrera()`).
2. **Mapa 2 cuadrado y más grande**: en esa versión `cuadrado = true` (en v16
   pasó a ser `forma = FORMA_CUADRADO`), panel de `200×200`
   (antes `155×155`) y semilado `74` (antes radio `58`). `punto()` reparte el
   avance por los 4 lados, empezando arriba al medio y yendo en sentido horario,
   así que los puntos no se quedan frenados en las esquinas.
3. **Otro paisaje**: cielo atardecido distinto, sol grande a la izquierda,
   **mesas planas rojizas y cactus** en vez de las montañas azules, y suelo
   color arena. El panel del minimapa se corre a `width-125`, `height-125`
   para que la caja más grande no se salga de la pantalla.
4. **La carretera NO cambia**: bordes rojo/blanco, asfalto gris, línea amarilla
   y meta a cuadros siguen iguales en los tres mapas. Solo cambia el entorno.
5. En esa versión el mapa 3 seguía usando el dibujo clásico del mapa 1.

## Cambio 15 → 16

Pediste el mapa 3 con diseño propio, más grande, de nieve, con otra forma y con
detalles en la carretera (y arena también en el mapa 2):

1. **Tercera forma**: el campo `cuadrado` se cambió por `forma`, con tres
   constantes (`FORMA_CIRCULO`, `FORMA_CUADRADO`, `FORMA_HEXAGONO`). El hexágono
   se dibuja con `beginShape()`/`vertex()` y `punto(t, r)` recorre sus 6 lados a
   velocidad uniforme (0,5r + 5r + 0,5r = 6r), así que los autos no se frenan en
   las esquinas.
2. **El más grande**: panel de `244×244` y radio `94` (contra 200/74 del mapa 2
   y 155/58 del mapa 1). El centro se corre a `width-148`, `height-148` para que
   no se salga de la ventana de 900×700.
3. **Diseño de nieve**: cielo nocturno azul, **luna** con cráteres, estrellas,
   copos que caen con `frameCount`, montañas con cumbre blanca y pinos nevados.
4. **Detalles en la carretera**: `dibujarDetalles(zCerca, zLejano)` se llama al
   final de cada banda. El mapa 2 deja **manchas de arena** semitransparentes;
   el mapa 3 deja **placas de hielo** y **bancos de nieve** en los bordes. Como
   usan la `z` de la banda, se desplazan con la pista. El asfalto, los cordones,
   la línea central y la meta siguen siendo los mismos.
5. Se compiló con **Finished.** y se probó una copia que arrancaba en la carrera
   3: abrió sin errores.

## Cambio 16 → 17 (el actual)

Pediste una clase nueva para ordenar el código y un menú de pausa:

1. **Cuarta pestaña `Interfaz.pde`**: saqué de `RetroRace.pde` el HUD, el menú
   inicial, el resultado, la pantalla de campeón y las scanlines. Ahora viven en
   la clase `Interfaz`, que usa `vueltaActual()` y `puestoActual()` del sketch
   principal. El archivo principal quedó solo con la lógica de carrera.
2. **Estado `PAUSA`**: agregué `final int PAUSA = 4`. Con `P` se entra y se sale;
   al pausar se apaga `ace` para que el auto no siga acelerando y la selección
   arranca siempre en "Despausa".
3. **Cuatro opciones**: `despausa()` vuelve a `CORRIENDO`; "Reiniciar" llama a
   `iniciarCarrera()` sin tocar el número de carrera; "Empezar de nuevo de 0"
   pone `carrera = 1`, limpia `ganoCarrera` y reinicia; "Salir" llama a `exit()`.
   En la pausa, A/D mueven el índice con `ui.mover()` y W ejecuta la opción.
4. **Verificación**: compiló con **Finished.** y probé en una copia temporal que
   las cuatro opciones responden, inclusive que **Salir cierra el sketch**.

---

# Parte 3 — Errores que encontré y cómo los solucioné (contado por mí)

### Cómo fui resolviendo los errores, paso a paso

1. **Empecé con otra idea y la descarté.** Primero hice *Evasión Urbana*, pero
   cuando me pediste carreras me di cuenta de que no era lo que quería. Borré ese
   sketch y creé `RetroRace` desde cero: pista recta, un rival, tres carreras,
   meta, HUD y pantallas.
2. **La vista se me bugeaba y parpadeaba.** La proyección vieja dividía por cero
   cuando el desplazamiento caía en `z = -12`. Cambié la escala por
   `1 / (1 + z * 0.012)`, que siempre da un número válido, y dibujé las franjas
   de lejos a cerca. También puse una última banda que tapa el borde inferior
   para que no quedara un hueco abajo. En esa prueba apareció otro error:
   `arcMode(OPEN)` no existe en Processing 4.1.3, así que dibujé el circuito con
   `ellipse()` y `rect()`.
3. **Los autos se veían chiquitos y se hacían muy adelante.** Los rivales medían
   9 píxeles contra 62 del jugador y, al adelantarlos, los recolocaba 320 a 800
   unidades por delante. Los dibujé de 52×78 y saqué todos los saltos de
   distancia: ahora el carril y la velocidad se acercan de a poco con
   `constrain()`. Además calculé el carril según el ancho real de la pista para
   que ninguno se saliera del asfalto en el horizonte.
4. **No se podía alcanzar al primero y todos corrían juntos.** Les di
   velocidades propias (15,2–16,8) con oscilación y una parrilla más abierta.
   Bajé mi máximo de 19 a 18 para que la ventaja fuera de solo 1,5 y el líder
   quedara alcanzable.
5. **Cuando frenaba, ellos también bajaban.** Su velocidad dependía de la mía,
   así que les di un ritmo independiente para que sigan corriendo aunque yo
   suelte W. Cuando me daban una vuelta, se quedaban 9000 unidades delante y
   desaparecían; lo arreglé usando distancia relativa entre `-CIRC/2` y
   `+CIRC/2`, para que vuelvan a entrar por abajo y me pasen por detrás.
6. **La meta solo se veía en el minimapa.** La dibujé también en la pista
   principal como franja a cuadros con la palabra `META`. Mi punto celeste estaba
   sobre la línea gris y parecía fuera de la pista, así que lo pasé a
   `radio * 0.90`, dentro del circuito.
7. **Las colisiones no se sentían.** El margen era demasiado chico. Lo amplié a
   `dx < 0.34` y `z` entre -100 y 100, e hice que el choque sea en dos sentidos:
   si me chocan desde atrás me empujan (o me quitan velocidad en carreras 2 y 3)
   y si yo los choco por detrás ellos aceleran y yo pierdo velocidad, sin mover
   la distancia de golpe.
8. **Arrancaba demasiado rápido y era demasiado fácil.** Arranqué en 4,5 con
   aceleración de 0,055 por frame y moderé los empujones (`vel += 1.2`, turbo
   2.0). Así voy ganando velocidad de a poco.
9. **Todo estaba en un solo archivo.** Separé los rivales en `Rival.pde` con sus
   propios métodos. Después separé el entorno en `Mapa.pde` y, al final, saqué el
   HUD, los menús y las scanlines a `Interfaz.pde`. El sketch principal quedó
   dedicado a la lógica de carrera.
10. **El bloqueo era permanente y no podía pasar.** Los bots igualaban mi
    velocidad y se ponían al 100% en mi carril. Lo convertí en una ola
    (`bloqueo()`) con fase distinta por rival y dejé el carril objetivo al 90%,
    para que en los momentos en que aflojan pueda alcanzarlos y esquivarlos.
    También saqué del menú la explicación de cada carrera para mantener la
    sorpresa.
11. **Los mapas se veían iguales y cambiarlos era riesgoso.** Como el paisaje y
    el minimapa estaban mezclados en el sketch, crear otro mapa significaba
    tocar muchas funciones. Con `Mapa.pde` bastó crear otro objeto. Hice el mapa
    2 cuadrado, más grande y desértico con arena en la pista, y el mapa 3
    hexagonal, el más grande, de nieve con hielo en la pista. La carretera quedó
    igual en los tres.
12. **No había forma de pausar.** Agregué `P` para abrir el menú y la clase
    `Interfaz` con cuatro opciones: **Despausa**, **Reiniciar**, **Empezar de
    nuevo de 0** y **Salir**. En la pausa, A/D eligen y W confirma. Probé cada
    opción, incluso que **Salir cierra el sketch**, y volví a compilar con
    **Finished.** sin errores.

Ahora, abajo, dejo cada error con lo que me pasó y cómo lo resolví.

## Error 1: `arcMode(OPEN)` no existe

Al compilar la versión 2 apareció:

```
RetroRace.pde:53: The function arcMode(int) does not exist.
```

**Me pasó:** Processing 4.1.3 no tiene esa función.
**Lo resolví:** sacar la línea. Los arcos ya se dibujan abiertos por defecto.
Después de eso la compilación terminó en **Finished.**

## Error 2: la vista se bugeaba / parpadeaba

En la versión 3 la escala era `60 / (z + 12)` y el desplazamiento se calculaba
con `off = dist % 40`, restando `off` a cada segmento. Cuando `off` valía cerca
de 12, el segmento más cercano tenía `z = -12` y la fórmula **dividía por cero**.
Eso generaba coordenadas enormes y el parpadeo que viste.

**Lo resolví:** cambiar la proyección por `escala(z) = 1 / (1 + z * 0.012)` y
hacer que todas las bandas tengan `z >= 0`. Ya no existe ningún valor de `z`
que pueda romper la división.

## Error 3: quedaba un hueco en el borde inferior

Con el desplazamiento viejo, cuando `off` se acercaba al tamaño de segmento,
la última franja se iba hacia arriba y la parte de abajo de la pantalla quedaba
sin asfalto: otro parpadeo.

**Lo resolví:** después del bucle de bandas se dibuja siempre
`dibujarBanda(0, off)`, que cubre el tramo desde la cámara hasta la primera
banda. El borde inferior queda tapado en todo momento.

## Error 4: los autos contrarios eran diminutos

Se dibujaban con `ancho = max(9, 9 * escala(z))`, o sea 9 píxeles en la
distancia, contra 62 del auto del jugador.

**Lo resolví:** tamaño base 52×78 y factor
`f = 0.75 + 0.25 * escala(z)`. Ahora van entre 40 y 52 píxeles de ancho: casi
como el tuyo, pero conservando un poco de profundidad.

## Error 5: los autos se hacían "tan más adelante" que el tuyo

En la versión anterior, al adelantar un rival se lo recolocaba con
`dist + 320 + random(0, 480)`. En una carrera eso no tiene sentido: aparecía un
auto que ya habías pasado, muy por delante.

**Lo resolví:** eliminar el reciclaje por completo. Cada rival tiene una sola
distancia real que solo aumenta con su velocidad. Además se achicó la diferencia
de velocidad (13,74–13,83 contra 14 del jugador) para que el grupo se mantenga
cerca y los adelantamientos sean graduales.

## Error 6: los autos se dibujaban en capas y se superponían mal

Se recorrían capas de 40 en 40 y se dibujaba cada auto cuando caía en una capa.
Los autos podían quedar tapados por otros o saltar entre capas.

**Lo resolví:** ordenar los 6 rivales por distancia con un ordenamiento de
inserción y dibujarlos de lejos a cerca. El más cercano siempre queda encima.

## Error 7: W se perdía al apretar A o D (versión 1)

Processing guarda en `key` solo la última tecla presionada. Si tenías W
apretada y apretabas A, el auto frenaba.

**Lo resolví:** usar `keyPressed()` y `keyReleased()` con tres booleanas
(`izq`, `der`, `ace`). Así se pueden combinar las tres teclas.

## Error 8: el choque se penalizaba en cada frame (versión 1)

Mientras los autos seguían superpuestos, `vel *= 0.55` se aplicaba 60 veces por
segundo y el auto quedaba casi detenido.

**Lo resolví:** contador `golpe = 30`. Después de un choque se esperan 30 frames
antes de volver a detectar colisiones.

## Error 9: el auto podía salirse de la pista (versión 1)

**Lo resolví:** `constrain(xJugador, -0.9, 0.9)` para el eje horizontal.

## Error 10: los 6 autos corrían en fila y no se podían alcanzar (versión 4)

**Me pasó:** todos tenían velocidades casi iguales (13,74–13,83) y partían con
separaciones regulares de 45 unidades. Además el jugador arrancaba desde cero:
mientras aceleraba, los rivales ganaban casi 700 unidades y quedaban lejos.

**Lo resolví:** velocidad base distinta por rival más una oscilación
`sin(frameCount * 0.006 + i * 1.25)`, largada rodando en 14,5 y velocidad máxima
del jugador subida a 16,5. Ahora los autos se separan, cambian de ritmo y se
pueden alcanzar.

## Error 11: el minimapa no mostraba dónde estaba la meta

**Me pasó:** solo se dibujaban los círculos y los puntos de los autos.

**Lo resolví:** dibujar arriba del círculo una línea radial amarilla con 6 cuadros
blancos y negros alternados y la etiqueta `META`. El punto cian pasa por esa
línea una vez por vuelta.

## Error 12: los autos iban en carriles fijos (versión 5)

**Me pasó:** `xRival[i]` se cargaba una vez en `setup()` y nunca cambiaba.

**Lo resolví:** función `carrilRival(i)` con dos senos y `constrain(..., -0.85,
0.85)`. Los autos serpentean libremente pero siempre dentro de la carretera.

## Error 13: un choque desde atrás frenaba al jugador (versión 5)

**Me pasó:** cualquier contacto aplicaba `vel *= 0.72`, sin importar si el otro
auto venía por delante o por detrás. Además, el límite `min(vel, 16.5)` borraba
cualquier impulso al frame siguiente.

**Lo resolví:** distinguir `z < 0` (choque desde atrás) de `z > 0` (por delante).
Si viene de atrás: `vel += 1.8`, `dist += 12` y `turbo = 3.5`; el límite pasa a
ser `16.5 + turbo` y el turbo baja 0.03 por frame. Si viene de adelante, solo
`vel *= 0.95`, sin velocidad negativa.

## Error 14: los rivales se detenían cuando el jugador frenaba (versión 6)

**Me pasó:** `velocidadRival(i)` devolvía `vel * (...)`. Como `vel` baja a 0 cuando
se suelta W, los rivales también bajaban a 0.

**Lo resolví:** darles una base propia `16.2 + carrera * 0.02`, parecida a la
velocidad normal del jugador pero **independiente** de `vel`. Ahora siguen
corriendo aunque el jugador esté quieto.

## Error 15: la meta solo se veía en el minimapa (versión 6)

**Me pasó:** el cuadrito amarillo existía solo en `dibujarMinimapa()`; la carretera
no tenía ninguna señal de la meta.

**Lo resolví:** función `dibujarLineaMeta()` en la pista principal. Calcula
`CIRC - (dist % CIRC)` y pinta una franja a cuadros de 10x2 con bordes amarillos
cuando la meta está entre 12 y 1500 unidades delante del auto.

## Error 16: los 6 autos corrían siempre juntos (versión 7)

**Me pasó:** todos tenían la misma velocidad base (16,2) y partían con apenas 40
unidades de separación, así que el grupo se mantenía compacto toda la carrera.

**Lo resolví:** base distinta por rival (`15.2 + carrera * 0.01 + i * 0.32`) con
dos senos de ritmo y parrilla abierta (`40 + i * 70`). Ahora se estiran y se
separan, sin reciclaje y sin que el jugador pierda la posibilidad de alcanzarlos.

## Error 17: no se podía alcanzar al primero (versión 8)

**Me pasó:** el rival más rápido llegaba a 16,8 y el jugador solo a 16,5.

**Lo resolví:** techo de 16,5 para todos los bots (`MAX_RIVAL`) y velocidad máxima
del jugador subida a 19 (`MAX_JUGADOR`), 2,5 más. El líder corre a la misma
velocidad máxima que antes tenía el jugador, pero ahora sí se lo alcanza.

## Error 18: los autos se salían de la carretera en la distancia (versión 8)

**Me pasó:** `carrilX()` sumaba `lane * 260 * (0.55 + 0.45 * escala(z))`. Ese 260
era fijo, pero la pista se angosta con `wDe(z)`: en el horizonte el desplazamiento
era mayor que el ancho del asfalto.

**Lo resolví:** `carrilX()` usa `lane * wDe(z) * 0.82`. Como el carril está entre
-0.85 y 0.85, el auto siempre queda dentro del borde de la pista.

## Error 19: al dar una vuelta, los rivales no volvían a pasar (versión 8)

**Me pasó:** la vista usaba `z = distRival[i] - dist` sin cerrar el circuito. Si un
rival te sacaba una vuelta, `z` valía casi 9000 y se lo saltaba por estar fuera
de la vista; nunca reaparecía por detrás.

**Lo resolví:** función `relZ()` que reduce la diferencia al rango -CIRC/2…+CIRC/2.
Con `z` negativo el auto entra desde abajo y te pasa por detrás; se dibuja con
`zDraw = max(z, -40)` para que la proyección siga siendo segura. Los choques usan
la misma función, así que el empujón por detrás también funciona al ser doblado.

## Error 20: parecía que los autos no tenían colisión (versión 9)

**Me pasó:** el margen era muy chico (`dx < 0.28` y `z` de -80 a 60). Como los
rivales cambian de carril todo el tiempo, era difícil que coincidieran justo en
ese rango. Además, si el jugador chocaba por detrás solo perdía un 5% de velocidad
y el rival no se movía, así que no se notaba ningún efecto.

**Lo resolví:** margen ampliado a `dx < 0.34` y `z` de -100 a 100. Choque en dos
sentidos: rival por detrás empuja al jugador; jugador por detrás empuja al rival
(`distRival[i] += 12`) y pierde velocidad (`vel *= 0.86`). Aviso `¡GOLPE!` en el
HUD para confirmar el contacto.

## Error 21: el jugador arrancaba demasiado rápido (versión 9)

**Me pasó:** la largada era `vel = 14.5` y W sumaba 0,15 por frame: en medio segundo
ya estaba en 19, así que no había una etapa de "ir ganando velocidad".

**Lo resolví:** largada en `vel = 4.5` y aceleración de 0,055 por frame (sin W se
baja solo 0,035). Al principio los bots van delante; en unos 4 segundos el jugador
llega a 19 y los alcanza de a poco.

## Error 22: el jugador la tenía demasiado fácil (versión 10)

**Me pasó:** el máximo del jugador era 19 contra 16,5 de los bots (ventaja de 2,5)
y un empujón por detrás sumaba 1.8 más turbo de 3,5. Al ver el juego se notaba
que podía alcanzarlos demasiado rápido.

**Lo resolví:** `MAX_JUGADOR` bajó a **18** (ventaja de solo 1,5) y el empujón se
moderó a `vel += 1.2` con turbo 2.0. Además, todo el código de los rivales se
movió a la clase `Rival` en `Rival.pde`, para que el sketch principal quede más
limpio y sea más fácil de explicar.

## Error 23: el punto celeste parecía estar fuera de la pista (versión 11)

**Me pasó:** en el minimapa el punto del jugador se dibujaba con `radio = mr`, es
decir, exactamente sobre la circunferencia gris que marca el borde. Los puntos de
los rivales estaban entre `mr * 0.82` y `mr * 0.97`, dentro del circuito.

**Lo resolví:** usar `radio = mr * 0.90` y tamaño 9 para el punto cian, parecido a
los puntos de los bots y lejos del borde gris.

## Error 24: carreras 2 y 3 no eran más difíciles (versión 11)

**Me pasó:** `velocidad()` usaba el mismo techo 16,5 en las tres carreras y los
choques por detrás siempre empujaban al jugador hacia adelante, así que ganar la
primera no preparaba para las siguientes.

**Lo resolví:** en carreras 2 y 3 los bots buscan el carril del jugador cuando lo
siguen de cerca y le quitan velocidad (`vel -= 1.4`, sin turbo). En la carrera 3
además suman 0,8 a la base y tienen techo 17,4, con lo que la ventaja del jugador
baja a 0,6. El `dist -= 8` que se usó acá se sacó en v13 (ver error 25).

## Error 25: los rivales parecían teletransportarse delante (versión 12)

**Me pasó:** dos saltos. Por un lado, los choques cambiaban `dist` directamente
(`+12` al jugador, `-8` en carreras 2/3), así que un auto podía pasar de estar
detrás a estar delante en un frame. Por otro, `carril()` mezclaba de golpe el
carril del bot con el del jugador (`lerp(..., 0.8)`), pareciendo que aparecía
encima.

**Lo resolví:** ningún choque toca `dist` ahora. `velocidadObjetivo()` y
`carrilObjetivo()` solo definen a dónde quiere ir cada bot, y `actualizar()`
acerca la velocidad (máx. 0,18 por frame) y el carril (máx. 0,018 por frame) con
`constrain()`. Los bots se quedan delante en tu línea y tenés que esquivarlos.

## Error 26: era imposible pasar (versión 13)

**Me pasó:** el bloqueo era permanente. Mientras estuvieras cerca, cada bot
igualaba tu velocidad (hasta su techo) y se ponía al 100% en tu carril, así que
no había momento en que aflojara. Además el menú decía qué pasaba en cada
carrera y quitaba sorpresa.

**Lo resolví:** `bloqueo()` es una ola 0–1 con fase distinta por rival. En la
parte alta tapan; en la baja vuelven a su ritmo y carril, y ahí se puede pasar.
El carril objetivo llega solo al 90% del tuyo y la velocidad se interpola con la
normal. Se sacó la línea del menú que explicaba las carreras.

## Error 27: el mapa estaba mezclado en el sketch principal (versión 14)

**Me pasó:** el cielo, las montañas, los colores del pasto y todo el minimapa
estaban escritos directamente en `RetroRace.pde`. Para cambiar de mapa habría
que modificar muchas funciones distintas y con números repetidos (`mr`, `155`,
colores), con riesgo de romper la carrera.

**Lo resolví:** se creó la clase `Mapa` en `Mapa.pde`. El sketch principal solo
llama a `mapa.dibujarCielo()`, `mapa.suelo(claro)`, `mapa.borde(claro)`,
`mapa.asfalto(claro)` y `mapa.dibujarMinimapa(rivales, dist)`. Así, para cambiar
de mapa alcanza con crear otro objeto con otro `id`. La lógica de carrera, las
colisiones y los rivales no se tocaron.

## Error 28: faltaba el tercer mapa y la pista no tenía detalles (versión 15)

**Me pasó:** después del mapa 2, la carrera 3 seguía mostrando el circuito clásico
y los tres entornos solo cambiaban el cielo y el suelo. La carretera era siempre
idéntica y no transmitía la idea de nieve ni de arena.

**Lo resolví:** se agregó `configurarNieve()` con `FORMA_HEXAGONO`, el panel más
grande y un paisaje propio, y se sumó `dibujarDetalles(zC, zL)` para que el mapa
2 deje arena y el 3 hielo/nieve sobre la pista. El asfalto y los cordones no
cambiaron: los detalles se dibujan encima y se mueven con cada banda.

## Error 29: no podía pausar y la interfaz estaba mezclada (versión 16)

**Me pasó:** el HUD, el menú inicial, el resultado, el campeón y las scanlines
estaban dentro de `RetroRace.pde`, mezclados con la lógica de carrera. Además no
había ninguna tecla para detener la carrera: si quería volver al menú o salir,
tenía que cerrar la ventana a la fuerza.

**Lo resolví:** creé `Interfaz.pde` con la clase `Interfaz` y el estado `PAUSA`.
Con `P` entro/salgo de la pausa; A/D eligen entre **Despausa**, **Reiniciar**,
**Empezar de nuevo de 0** y **Salir**, y W confirma. `pausar()` apaga `ace` para
que el auto no acelere mientras elijo. Probé las cuatro opciones en una copia
temporal, incluso que "Salir" cierra el sketch.

---

# Parte 4 — Verificación final

Después de cada cambio se compiló con:

```
processing-java --sketch=RetroRace --build
```

La última compilación terminó con **Finished.** (sin errores), con los cuatro
archivos (`RetroRace.pde`, `Rival.pde`, `Mapa.pde` e `Interfaz.pde`) en la misma
carpeta del sketch. El juego se abre desde Processing 4.1.3 → `Archivo >
Sketchbook > RetroRace` → **Run**, y en el IDE se ven cuatro pestañas:
`RetroRace`, `Rival`, `Mapa` e `Interfaz`. También se probaron copias que
arrancaban directamente en las carreras 2 y 3 para revisar los mapas cuadrado y
hexagonal: ambas abrieron sin errores. El menú de pausa se probó completo:
`P` abre, A/D recorren las cuatro opciones, W confirma y "Salir" cierra.

Resultado final: vista recta estable, 6 rivales del tamaño del jugador que
serpentean **dentro del asfalto** con ritmos distintos y se separan; el jugador
sale **último (P7) y despacio (4,5)**, y manteniendo W sube hasta 18 para
alcanzar al líder poco a poco. En la **carrera 1** los choques por detrás lo
empujan hacia adelante; en la **carrera 2** los bots se ponen delante **en su
carril** y le quitan velocidad para no dejarlo pasar; en la **carrera 3** además
corren más rápido (techo 17,4) y hacen lo mismo. El bloqueo va en olas y no todos
tapan a la vez: en los momentos en que aflojan podés alcanzarlos y **pasarlos
esquivando**. Nadie se teletransporta: el carril y la velocidad se ajustan de a
poco. El menú no explica la dificultad de cada carrera. El punto cian del
minimapa queda **dentro del circuito**, como los
puntos de los rivales. El **mapa 1** es el clásico de círculo verde; el **mapa 2**
tiene minimapa cuadrado y más grande, paisaje desértico con mesas y cactus y
manchas de arena en el asfalto; el **mapa 3** tiene minimapa hexagonal (el más
grande), nieve, luna, pinos y placas de hielo en la pista. En los tres la
carretera es la misma. Carrera larga de 4 vueltas, meta a cuadros visible en el
minimapa y en la pista, controles A/D/W, tecla `P` de pausa con sus cuatro
opciones, y pantallas de resultado y campeón.
