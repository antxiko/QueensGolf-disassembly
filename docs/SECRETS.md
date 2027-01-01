# Secrets

## The L key loads another course

![TAPE SET](imagenes/cinta.png)

On the one or two player menu, press **L**. The game does not say so anywhere, but it asks for a tape: "TAPE SET". If it finds it, it replaces the 18 holes with the ones on the tape.

The tape needs a name that begins with **GOLF**, followed by 756 bytes: 720 for the layouts, 40 per hole, and 36 for the place where each one starts. The pictures, the flags and the par are still the cartridge's.

We do not know whether ASCII ever sold any. In 1985 it released another cartridge, *Queen's Golf Training Center*, which we have not opened yet.

## A whole hole in 40 bytes

Each hole is **40 pieces**, eight by five, chosen from 78. A tree, a corner of a lake, a bit of green... 720 bytes are enough for all 18.

## Square roots by subtracting

To work out the metres left, the game needs a square root. It gets it with an old trick: from a number you take away **1, 3, 5, 7...** and when you cannot go on, the number of times you have subtracted is the root. The routine is `raiz_cuadrada` (0x87CD).

## There are only eight winds

It looks as if every hole brings a different wind, with eight directions and eight strengths: 64 in all. But both numbers come from the same place, the processor's R register, read twice **with always the same distance between the two**. So they are tied together: each direction has a single strength. It held in all 18 holes we played.

## The trees, sometimes

If the ball goes low among the trees, **it does not always hit one**. The game uses the processor's R register, which keeps changing by itself: with the ball less than sixteen units high, it hits about six times out of ten.

## No record when you play alone

The record it starts with is 72, the par of the course. Our program did it in **59**, and at the end the game still said "HI-SCORE 72", as you can see on [the page of the holes](THE-HOLES.html).

It is no slip of our program. With a single player, the closing routine **skips the part that notes the record**. It can only be beaten by playing in twos.
