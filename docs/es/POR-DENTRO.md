# Por dentro

| | |
|---|---|
| Bytes explicados | 16.384, el 100 % |
| Código | 7.961 bytes |
| Datos | 8.423 bytes |
| Instrucciones | 3.718 |
| Comentadas | 1.491, el 40,1 % |
| Rutinas y etiquetas | 441 |
| sha1 del volcado | `1f72e0cd58afe22075a129ac854bbdce0704b0c8` |

El listado reensambla en **el mismo cartucho, byte a byte**. De los comentarios, 167 están escritos a mano, además de los nombres de las rutinas; el resto dicen qué variable, qué dato o qué rutina es cada cosa.

## La física de una bola

La bola tiene posición, velocidad y altura, y cada punto de la pantalla son 32 unidades. En cada paso:

- avanza lo que diga la velocidad,
- el viento le suma o le quita un poco **cada cuatro pasos**,
- pierde casi nada en el aire y mucho más rodando,
- y la altura sube menos cada vez, hasta que baja.

Al salir del palo se le añade **un pellizco de azar**, menos con el putt. Dos golpes iguales no caen en el mismo sitio.

La curva del efecto es otro truco: una parte de la velocidad de un lado, un veinticincoavo, se convierte en **un empujón hacia el otro**.

## Qué pisa la bola

No hay un mapa aparte: se mira **qué dibujo hay debajo**. Nueve clases de dibujo y, si no es ninguna, calle. Cuanto más alta va la bola, menos clases se miran: por encima de 40, ninguna.

## El mismo músico

El motor de sonido es, instrucción por instrucción, **el mismo que el de [Manes](https://antxiko.github.io/Manes-disassembly/es/)**, publicado por ASCII el mismo año.

## Lo que sobra

- Una segunda forma de ver el campo, entre la entera y la del green, **a medio hacer**: queda la rutina que decidía cuándo usarla, pero un salto pasa por encima y sus datos son todo ceros.
- Una multiplicación grande y tres trozos del sonido, que no llama nadie.

## Qué se ha comprobado

- La vuelta entera de 18 hoyos, seguida y solo con las teclas, en nuestro emulador.
- La tecla L hasta que pide la cinta. Cargar un campo no lo hemos probado, porque no tenemos ninguno.
- Las partidas a dos y el mando los hemos leído, no jugado.
- No está probado en un MSX de verdad.
