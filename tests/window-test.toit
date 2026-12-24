// Copyright (C) 2026 Toit contributors.
// Use of this source code is governed by a Zero-Clause BSD license that can
// be found in the TESTS_LICENSE file.

import expect show *

import pixel-display show *

import .memory-driver

main:
  MemoryDriver.ALL.do: test-shadow it
  test-multiple-backgrounds
  test-remove-all
  test-missing-position
  test-commit

/// Shadows don't throw on displays that can't blur.
test-shadow kind/int:
  [0, 5].do: | blur-radius/int |
    driver := MemoryDriver kind
    display := driver.display
    display.background = 0
    border := ShadowRoundedCornerBorder --blur-radius=blur-radius
    display.add
        Div.clipping --x=8 --y=8 --w=24 --h=24 --background=1 --border=border
    display.draw
    expect-equals 1 (driver.pixel 20 20)
    expect-equals 0 (driver.pixel 50 20)

test-multiple-backgrounds:
  driver := MemoryDriver FLAG-GRAY-SCALE
  display := driver.display
  background := MultipleBackgrounds [
    10,
    MultipleBackgrounds [20],
  ]
  display.add (Div --x=8 --y=8 --w=10 --h=10 --background=background)
  display.draw
  expect-equals 100 (driver.count 20)
  expect-throw "INVALID_ARGUMENT": MultipleBackgrounds ["red"]

test-remove-all:
  div := Div --x=0 --y=0
  div.remove-all
  div.add (Div --x=0 --y=0)
  div.remove-all
  div.remove-all

/// Without a position the element is at 0, 0, as for the other elements.
test-missing-position:
  [Div --w=10 --h=10 --background=1, Div.clipping --w=10 --h=10 --background=1].do: | div/Div |
    driver := MemoryDriver FLAG-GRAY-SCALE
    display := driver.display
    display.background = 0
    display.add div
    display.draw
    expect-equals 100 (driver.count 1)
    // The change is found as well.
    div.background = 2
    display.draw
    expect-equals 100 (driver.count 2)

  driver := MemoryDriver FLAG-GRAY-SCALE
  display := driver.display
  display.add (Div.clipping --background=1)
  display.draw
  expect-equals 0 (driver.count 1)

/// The driver gets the area that changed.
test-commit:
  MemoryDriver.ALL.do: | kind/int |
    driver := MemoryDriver kind
    display := driver.display
    div := Div --x=8 --y=16 --w=8 --h=8 --background=1
    display.add div
    display.draw
    expect-equals [0, 0, 64, 48] driver.commits.last
    div.background = 0
    display.draw
    expect-equals [8, 16, 16, 24] driver.commits.last
    display.draw
    expect-equals [0, 0, 0, 0] driver.commits.last
