# Secretos

## La tecla L carga otro campo

![TAPE SET](../imagenes/cinta.png)

En el menú de uno o dos jugadores, aprieta la **L**. El juego no lo dice en ninguna parte, pero pide una cinta: "TAPE SET". Si la encuentra, sustituye los 18 hoyos por los que traiga.

La cinta tiene que llevar un nombre que empiece por **GOLF**, y detrás 756 bytes: 720 para los planos, 40 por hoyo, y 36 para el sitio de salida de cada uno. Los dibujos, las banderas y el par siguen siendo los del cartucho.

No sabemos si ASCII llegó a vender alguna. En 1985 sacó otro cartucho, *Queen's Golf Training Center*, que no hemos abierto todavía.

## Un campo entero en 40 bytes

Cada hoyo son **40 piezas**, ocho por cinco, elegidas entre 78. Un árbol, una esquina de lago, un trozo de green... Con 720 bytes caben los 18.

## Hacer raíces restando

Para saber los metros que faltan, el juego necesita una raíz cuadrada. La saca con un truco viejo: a un número se le van quitando **1, 3, 5, 7...** y cuando ya no se puede más, las veces que se ha restado son la raíz. Es la rutina `raiz_cuadrada` (0x87CD).

## Solo hay ocho vientos

Parece que cada hoyo trae un viento distinto, con ocho direcciones y ocho fuerzas: 64 posibles. Pero los dos números salen del mismo sitio, el registro R del procesador, leído dos veces **con siempre la misma distancia entre una y otra**. Así que van atados: a cada dirección le toca una sola fuerza. En los 18 hoyos que jugamos se cumplió siempre.

## Los árboles, a veces

Si la bola pasa bajo entre los árboles, **no siempre choca**. El juego echa mano del registro R del procesador, que va cambiando solo: con la bola a menos de dieciséis de altura, choca unas seis veces de cada diez.

## Jugando solo no hay récord

El récord de salida es 72, el par del campo. Nuestro programa hizo **59**, y al acabar el juego siguió poniendo "HI-SCORE 72", como se ve en [la página de los hoyos](LOS-HOYOS.html).

No es un despiste del programa nuestro. Si juega uno solo, la rutina del final **se salta el trozo que apunta el récord**. Solo se puede batir jugando dos.
