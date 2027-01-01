# Under the hood

| | |
|---|---|
| Bytes explained | 16,384, 100% |
| Code | 7,961 bytes |
| Data | 8,423 bytes |
| Instructions | 3,718 |
| Commented | 1,491, 40.1% |
| Routines and labels | 441 |
| sha1 of the dump | `1f72e0cd58afe22075a129ac854bbdce0704b0c8` |

The listing reassembles into **the same cartridge, byte for byte**. Of the comments, 167 are written by hand, on top of the routine names; the rest say which variable, which data or which routine each thing is.

## The physics of a ball

The ball has a position, a speed and a height, and each dot on the screen is 32 units. At each step:

- it moves as far as its speed says,
- the wind adds or takes a little **every four steps**,
- it loses almost nothing in the air and much more while rolling,
- and the height grows less each time, until it comes down.

As it leaves the club it gets **a pinch of chance**, except with the putter. Two identical shots do not land in the same spot.

The curve of a spinning ball is another trick: part of the speed on one side, one twenty-fifth, turns into **a push towards the other**.

## What the ball is on

There is no separate map: the game looks at **which picture is underneath**. Nine classes of picture and, if it is none of them, fairway. The higher the ball, the fewer classes it checks: above 40, none.

## The same musician

The sound player is, instruction by instruction, **the same as in [Manes](https://antxiko.github.io/Manes-disassembly/)**, released by ASCII in the same year.

## Left over

- A second way of viewing the course, between the full one and the green, **half done**: the routine that decided when to use it is there, but a jump goes over it and its data are all zeros.
- A big multiplication and three bits of the sound player, which nobody calls.

## What has been checked

- The whole round of 18 holes, in a row and with the keys only, on our emulator.
- The L key up to where it asks for the tape. We have not tried loading a course, because we do not have one.
- Two-player games and the joystick we have read, not played.
- It has not been tested on a real MSX.
