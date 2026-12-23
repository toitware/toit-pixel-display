// Copyright (C) 2026 Toit contributors.
// Use of this source code is governed by a Zero-Clause BSD license that can
// be found in the TESTS_LICENSE file.

import pixel-display show *

/**
A driver for the tests, which keeps the pixels in memory.
The pixels are integers, as they are used for colors on the display.
*/
class MemoryDriver extends AbstractDriver:
  static ALL ::= [
    FLAG-TRUE-COLOR,
    FLAG-GRAY-SCALE,
    FLAG-SEVERAL-COLOR,
    FLAG-2-COLOR,
    FLAG-3-COLOR,
    FLAG-4-COLOR,
  ]

  width/int ::= 64
  height/int ::= 48
  kind/int
  pixels_/List
  /// The areas that were given to $commit.
  commits/List ::= []

  constructor .kind:
    pixels_ = List width * height: -1

  flags -> int: return kind | FLAG-PARTIAL-UPDATES

  /// Whether the display has one or two bits per pixel.
  is-bitmap -> bool:
    return kind == FLAG-2-COLOR or kind == FLAG-3-COLOR or kind == FLAG-4-COLOR

  x-rounding -> int: return is-bitmap ? 8 : 1
  y-rounding -> int: return is-bitmap ? 8 : 1

  display -> PixelDisplay:
    if kind == FLAG-TRUE-COLOR: return PixelDisplay.true-color this
    if kind == FLAG-GRAY-SCALE: return PixelDisplay.gray-scale this
    if kind == FLAG-SEVERAL-COLOR: return PixelDisplay.several-color this
    if kind == FLAG-2-COLOR: return PixelDisplay.two-color this
    if kind == FLAG-3-COLOR: return PixelDisplay.three-color this
    return PixelDisplay.four-gray this

  pixel x/int y/int -> int:
    return pixels_[x + y * width]

  /// Counts the pixels that have the given $color.
  count color/int -> int:
    result := 0
    pixels_.do: if it == color: result++
    return result

  commit left/int top/int right/int bottom/int -> none:
    commits.add [left, top, right, bottom]

  draw-true-color left/int top/int right/int bottom/int red/ByteArray green/ByteArray blue/ByteArray -> none:
    put_ left top right bottom: (red[it] << 16) | (green[it] << 8) | blue[it]

  draw-gray-scale left/int top/int right/int bottom/int pixels/ByteArray -> none:
    put_ left top right bottom: pixels[it]

  draw-several-color left/int top/int right/int bottom/int pixels/ByteArray -> none:
    put_ left top right bottom: pixels[it]

  draw-two-color left/int top/int right/int bottom/int pixels/ByteArray -> none:
    put-bits_ left top right bottom: | index bit |
      (pixels[index] >> bit) & 1

  draw-two-bit left/int top/int right/int bottom/int plane-0/ByteArray plane-1/ByteArray -> none:
    put-bits_ left top right bottom: | index bit |
      ((plane-0[index] >> bit) & 1) | (((plane-1[index] >> bit) & 1) << 1)

  put_ left/int top/int right/int bottom/int [block] -> none:
    w := right - left
    for y := top; y < (min bottom height); y++:
      for x := left; x < (min right width); x++:
        pixels_[x + y * width] = block.call (x - left) + (y - top) * w

  put-bits_ left/int top/int right/int bottom/int [block] -> none:
    w := right - left
    for y := top; y < (min bottom height); y++:
      for x := left; x < (min right width); x++:
        row := y - top
        pixels_[x + y * width] = block.call (x - left) + (row >> 3) * w (row & 7)
