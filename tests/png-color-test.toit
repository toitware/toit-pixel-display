// Copyright (C) 2026 Toit contributors.
// Use of this source code is governed by a Zero-Clause BSD license that can
// be found in the TESTS_LICENSE file.

import expect show *

import pixel-display show *
import pixel-display.png show *

import .memory-driver

// All images have 8x8 pixels, and the four columns on the left are drawn.  The
// ones on the right are transparent, except in ONE-BIT-OPAQUE, where they have
// another color.

ONE-BIT ::= #[
  137, 80, 78, 71, 13, 10, 26, 10, 0, 0, 0, 13, 73, 72,
  68, 82, 0, 0, 0, 8, 0, 0, 0, 8, 1, 3, 0, 0,
  0, 254, 193, 44, 200, 0, 0, 0, 6, 80, 76, 84, 69, 255,
  255, 255, 0, 0, 0, 85, 194, 211, 126, 0, 0, 0, 1, 116,
  82, 78, 83, 0, 64, 230, 216, 102, 0, 0, 0, 12, 73, 68,
  65, 84, 120, 156, 99, 248, 192, 128, 2, 1, 60, 16, 7, 129,
  93, 52, 72, 1, 0, 0, 0, 0, 73, 69, 78, 68, 174, 66,
  96, 130,
]

ONE-BIT-OPAQUE ::= #[
  137, 80, 78, 71, 13, 10, 26, 10, 0, 0, 0, 13, 73, 72,
  68, 82, 0, 0, 0, 8, 0, 0, 0, 8, 1, 0, 0, 0,
  0, 236, 116, 131, 38, 0, 0, 0, 12, 73, 68, 65, 84, 120,
  156, 99, 248, 192, 128, 2, 1, 60, 16, 7, 129, 93, 52, 72,
  1, 0, 0, 0, 0, 73, 69, 78, 68, 174, 66, 96, 130,
]

TWO-BIT ::= #[
  137, 80, 78, 71, 13, 10, 26, 10, 0, 0, 0, 13, 73, 72,
  68, 82, 0, 0, 0, 8, 0, 0, 0, 8, 2, 3, 0, 0,
  0, 185, 97, 86, 24, 0, 0, 0, 9, 80, 76, 84, 69, 255,
  255, 255, 0, 0, 0, 255, 0, 0, 192, 201, 157, 176, 0, 0,
  0, 1, 116, 82, 78, 83, 0, 64, 230, 216, 102, 0, 0, 0,
  13, 73, 68, 65, 84, 120, 156, 99, 8, 101, 96, 192, 134, 0,
  33, 76, 2, 169, 47, 237, 87, 108, 0, 0, 0, 0, 73, 69,
  78, 68, 174, 66, 96, 130,
]

EIGHT-BIT ::= #[
  137, 80, 78, 71, 13, 10, 26, 10, 0, 0, 0, 13, 73, 72,
  68, 82, 0, 0, 0, 8, 0, 0, 0, 8, 8, 3, 0, 0,
  0, 243, 209, 78, 185, 0, 0, 0, 6, 80, 76, 84, 69, 255,
  255, 255, 0, 0, 0, 85, 194, 211, 126, 0, 0, 0, 1, 116,
  82, 78, 83, 0, 64, 230, 216, 102, 0, 0, 0, 16, 73, 68,
  65, 84, 120, 156, 99, 96, 4, 2, 6, 16, 160, 140, 1, 0,
  5, 8, 0, 33, 182, 172, 5, 123, 0, 0, 0, 0, 73, 69,
  78, 68, 174, 66, 96, 130,
]

COLORS ::= {
  FLAG-TRUE-COLOR: [0, 1, 0xff, 0xff0000, 0x123456, 0xffffff],
  FLAG-GRAY-SCALE: [0, 1, 85, 0xff],
  FLAG-SEVERAL-COLOR: [0, 1, 2, 0xff],
  FLAG-2-COLOR: [0, 1],
  FLAG-3-COLOR: [0, 1, 2],
  FLAG-4-COLOR: [0, 1, 2, 3],
}

BACKGROUNDS ::= {
  FLAG-TRUE-COLOR: 0x777777,
  FLAG-GRAY-SCALE: 0x77,
  FLAG-SEVERAL-COLOR: 0x77,
  FLAG-2-COLOR: null,
  FLAG-3-COLOR: 3,
  FLAG-4-COLOR: null,
}

main:
  COLORS.do: | kind/int colors/List |
    colors.do: | color/int |
      test-color kind color
  test-rgb

/// Draws images in a single color on a display of the given $kind.
test-color kind/int color/int:
  background := BACKGROUNDS[kind] or (color == 0 ? 1 : 0)
  images := [ONE-BIT, TWO-BIT, ONE-BIT-OPAQUE]
  driver := MemoryDriver kind
  if not driver.is-bitmap: images.add EIGHT-BIT
  images.do: | image/ByteArray |
    display := driver.display
    display.background = background
    display.add (Png --x=8 --y=8 --png-file=image --color=color)
    display.draw
    expect-equals color (driver.pixel 8 8)
    expected := image == ONE-BIT-OPAQUE ? 64 : 32
    expect-equals expected (driver.count color)

/// RGB values select the nearest color.
test-rgb:
  driver := MemoryDriver FLAG-3-COLOR
  [[0xffffff, 0], [0x101010, 1], [0xff0000, 2]].do:
    display := driver.display
    display.add (Png --x=8 --y=8 --png-file=ONE-BIT --color=it[0])
    display.draw
    expect-equals it[1] (driver.pixel 8 8)
