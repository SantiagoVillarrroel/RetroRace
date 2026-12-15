# Retro Race (vista recta tipo Top Gear + 3 mapas)

Juego retro de carreras en **Processing 4.1.3**. Proyecto individual de diciembre.

## De qué se trata

La pista se ve **recta hacia el horizonte**, con 6 autos rivales casi del mismo
tamaño que el tuyo. Arrancás siempre **último (P7)** y los bots salen en
posiciones P1–P6 distintas. Arrancás **despacio (4,5)** y manteniendo W vas
subiendo hasta **18**. En la **carrera 1** los bots no pasan de 16,5 (ventaja de
1,5). En las **carreras 2 y 3** a veces te tapan: se ponen delante en tu carril y
te quitan velocidad (en la 3, además, son más rápidos, techo 17,4). Pero **no
tapan siempre**: cada bot tiene su propia ola (`bloqueo()`), así que cuando
aflojan podés alcanzarlos y pasarlos esquivando con A/D. Nadie se teletransporta
y el menú no cuenta qué hace cada carrera, para que lo descubras jugando.
Se mueven libremente por la carretera (serpentean **dentro del asfalto**) con
ritmos distintos. Si te detenés, ellos siguen corriendo y, si te dan una
vuelta, **vuelven a aparecer por atrás y te pasan**. En la **carrera 1**, si te
chocan desde atrás te empujan hacia adelante; en las **carreras 2 y 3**, cuando
están tapando, te quitan velocidad. Si vos los chocás por detrás, ellos aceleran
un poco y vos perdés velocidad. Ningún choque cambia la distancia. El HUD muestra
`¡GOLPE!` o `¡EMPUJÓN!`. Internamente la carrera da vueltas a un circuito de
9000 unidades, que se muestra en el **minimapa** abajo a la derecha. Tu punto
celeste está **dentro del circuito**, como los de los rivales. La meta se ve
tanto en el minimapa (línea amarilla arriba) como en la **pista principal**
(franja a cuadros con la palabra `META`).

## Mapas

La **carretera es la misma en los tres**: asfalto gris, cordones rojo/blanco,
línea central amarilla y meta a cuadros. Lo que cambia es el entorno, la forma
del minimapa y los detalles sobre el asfalto:

- **Mapa 1 (carrera 1)**: minimapa **circular** verde, sol y montañas azules.
- **Mapa 2 (carrera 2)**: minimapa **cuadrado** y más grande, desierto con
  atardecer, mesas rojizas, cactus y **manchas de arena** en la pista.
- **Mapa 3 (carrera 3)**: minimapa **hexagonal**, el más grande, nieve con luna,
  estrellas, copos cayendo, montañas y pinos nevados, y **placas de hielo con
  bancos de nieve** en la pista.

Todo eso vive en la clase `Mapa` (`Mapa.pde`). Cada carrera crea su objeto con
`new Mapa(carrera)`.

3 carreras de 4 vueltas. Si ganás las tres aparece **Campeón**. La vista es
estable: la proyección nunca divide por cero y la pista no parpadea.

## Controles

| Tecla | Acción |
| --- | --- |
| `A` | Mover el auto a la izquierda |
| `D` | Mover el auto a la derecha |
| `W` | Acelerar (al soltarla, frena) |
| `P` | Pausa (pausas el juego) |
| `O` | Explicación (explicación del juego dentro del juego) |

W también arranca, pasa de carrera, reintenta y reinicia.

## Cómo ejecutarlo

1. Abrí Processing 4.1.3.
2. `Archivo > Sketchbook > RetroRace`.
3. Presioná **Run**. Sin librerías ni imágenes externas.

El sketch tiene tres pestañas: `RetroRace` (juego principal), `Rival` (clase de
los autos contrarios) y `Mapa` (paisaje, detalles de la pista y minimapa). Las
tres deben estar en la misma carpeta.

## Contenidos aplicados

- Variables, booleanas, arrays (`float[]`, `int[]`, `color[]`) y funciones propias.
- Condicionales, bucles `for` y eventos `keyPressed()` / `keyReleased()`.
- Dibujo: `rect()`, `ellipse()`, `triangle()`, `quad()`, `line()`, `fill()`,
  `stroke()`, `text()`.
- Perspectiva con `escala(z)`, `yDe(z)` y `wDe(z)`.
- `lerp()` para el cielo y `%` para el scroll de la pista.
- `cos()`, `sin()`, `TWO_PI`, `HALF_PI` para el minimapa circular.
- `constrain()`, `min()`, `max()`, `abs()`.
- `noSmooth()`, Courier New y scanlines (estilo retro).
