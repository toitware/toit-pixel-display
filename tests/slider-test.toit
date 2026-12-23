// Copyright (C) 2026 Toit contributors.
// Use of this source code is governed by a Zero-Clause BSD license that can
// be found in the TESTS_LICENSE file.

import expect show *

import pixel-display show *
import pixel-display.gradient show *
import pixel-display.slider show *

import .memory-driver

main:
  test-position-later
  test-position-from-style
  test-size-from-style
  MemoryDriver.ALL.do:
    test-colors it --horizontal
    test-colors it --no-horizontal
  test-gradient

/// The position can be given after the constructor.
test-position-later:
  [true, false].do: | horizontal/bool |
    driver := MemoryDriver FLAG-GRAY-SCALE
    slider := Slider --w=20 --h=20 --value=50 --background-lo=50 --background-hi=100 --horizontal=horizontal
    slider.value = 25
    slider.x = 8
    slider.y = 8
    display := driver.display
    display.add slider
    display.draw
    expect-equals 100 (driver.count 100)
    expect-equals 300 (driver.count 50)

test-position-from-style:
  driver := MemoryDriver FLAG-GRAY-SCALE
  display := driver.display
  display.add (Slider --w=20 --h=20 --value=50 --background-lo=50 --background-hi=100)
  display.set-styles [Style --type-map={"slider": Style --x=8 --y=8}]
  display.draw
  expect-equals 200 (driver.count 100)
  expect-equals 200 (driver.count 50)

/// The order of the width and the height in a style doesn't matter.
test-size-from-style:
  [{"w": 20, "h": 10}, {"h": 10, "w": 20}].do: | map/Map |
    [true, false].do: | horizontal/bool |
      driver := MemoryDriver FLAG-GRAY-SCALE
      display := driver.display
      display.add
          Slider --x=8 --y=8 --value=50 --background-lo=50 --background-hi=100
              --horizontal=horizontal
              --style=(Style map)
      display.draw
      expect-equals 100 (driver.count 100)
      expect-equals 100 (driver.count 50)

/// The backgrounds can be colors on all displays, and stay inside the slider.
test-colors kind/int --horizontal/bool:
  driver := MemoryDriver kind
  display := driver.display
  display.background = 0
  slider := Slider --x=8 --y=8 --w=20 --h=20 --value=50 --background-hi=1 --horizontal=horizontal
  display.add slider
  display.draw
  expect-equals 200 (driver.count 1)
  slider.value = 75
  display.draw
  expect-equals 300 (driver.count 1)

/// Backgrounds that aren't colors stay inside the slider, too.
test-gradient:
  [true, false].do: | horizontal/bool |
    [0, 90].do: | angle/int |
      driver := MemoryDriver FLAG-GRAY-SCALE
      display := driver.display
      display.background = 0
      gradient := GradientBackground --angle=angle --specifiers=[
        GradientSpecifier --color=0x505050 0,
        GradientSpecifier --color=0xa0a0a0 100,
      ]
      display.add
          Slider --x=8 --y=8 --w=20 --h=20 --value=50 --background-hi=gradient --horizontal=horizontal
      display.draw
      expect-equals (64 * 48 - 200) (driver.count 0)
      expect-not-equals 0 (driver.pixel 8 27)
      expect-equals 0 (driver.pixel 7 27)
      expect-equals 0 (driver.pixel 8 28)
