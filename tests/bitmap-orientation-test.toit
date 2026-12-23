// Copyright (C) 2026 Toit contributors.
// Use of this source code is governed by a Zero-Clause BSD license that can
// be found in the TESTS_LICENSE file.

import bitmap show *
import expect show *

import pixel-display show *

import .memory-driver

X ::= 24
Y ::= 24
W ::= 16
H ::= 4

// A bitmap where only the first pixel of the first line is set.
PIXELS ::= #[0x80, 0, 0, 0, 0, 0, 0, 0]

LIGHT ::= #[0xc0, 0xc0, 0xc0]
DARK ::= #[0, 0, 0]

main:
  MemoryDriver.ALL.do: | kind/int |
    [ORIENTATION-0, ORIENTATION-90, ORIENTATION-180, ORIENTATION-270].do: | orientation/int |
      [LIGHT + DARK, DARK + LIGHT].do: | palette/ByteArray |
        test kind orientation --palette=palette --alpha=#[0xff, 0xff]
        test kind orientation --palette=palette --alpha=#[0, 0xff]
        if kind == FLAG-TRUE-COLOR or kind == FLAG-GRAY-SCALE or kind == FLAG-SEVERAL-COLOR:
          // Uses a different way to draw.
          test kind orientation --palette=palette --alpha=#[0xff, 0xfe]

test kind/int orientation/int --palette/ByteArray --alpha/ByteArray:
  driver := MemoryDriver kind
  display := driver.display
  background := driver.is-bitmap ? 0 : 0x55
  display.background = background
  display.add (BitmapElement orientation palette alpha)
  display.draw

  // The pixels in the background color can't be distinguished on displays with
  // 1 or 2 bits, but the test runs with both palettes.
  ones-are-visible := not driver.is-bitmap or palette[3] == 0
  zeros-are-visible := alpha[0] != 0 and (not driver.is-bitmap or palette[0] == 0)

  driver.height.repeat: | y/int |
    driver.width.repeat: | x/int |
      // The position in the bitmap.
      column/int := ?
      line/int := ?
      if orientation == ORIENTATION-0:
        column = x - X
        line = y - Y
      else if orientation == ORIENTATION-90:
        column = Y - 1 - y
        line = x - X
      else if orientation == ORIENTATION-180:
        column = X - 1 - x
        line = Y - 1 - y
      else:
        column = y - Y
        line = X - 1 - x
      inside := 0 <= column < W and 0 <= line < H
      is-one := column == 0 and line == 0
      visible := inside and (is-one ? ones-are-visible : zeros-are-visible)
      expect-equals visible ((driver.pixel x y) != background)

class BitmapElement extends CustomElement:
  orientation/int
  palette/ByteArray
  alpha/ByteArray

  constructor .orientation .palette .alpha:
    super --x=0 --y=0 --w=64 --h=48

  custom-draw canvas/Canvas -> none:
    canvas.bitmap X Y
        --pixels=PIXELS
        --alpha=alpha
        --palette=palette
        --source-width=W
        --source-line-stride=2
        --orientation=orientation

  type -> string: return "bitmap"
