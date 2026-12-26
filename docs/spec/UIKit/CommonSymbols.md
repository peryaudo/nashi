<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/CommonSymbols

Which further names of Apple's system icons apps commonly use, and their sizes. The lookup rules
are those of [SymbolLookup](SymbolLookup.md): `UIImage(systemName:)`
(https://developer.apple.com/documentation/uikit/uiimage/init(systemname:), read 2026-12-23).

## Candidates

`common-symbol-candidates.tsv` names every candidate, the icon of Material Symbols
(`ThirdParty/material-symbols`) that would stand for it, and the simulator's answer.

- A candidate is composed from the parts of names the simulator already confirmed
  (`UIKit/SymbolNames`, [SymbolNames](SymbolNames.md)) and from the icon names of the set at its
  pinned commit. Nothing is taken from the SDK or from an Apple app. Only the oracle's answer makes a
  candidate a name.
- The icon has the meaning of the name; `-` marks a candidate for which the set has none. A circled
  or boxed name has a candidate icon only where the set draws that icon circled or boxed.
- A candidate joins `SystemIconTable` only when the oracle answers it with an image and its sizes
  are recorded.

## Recordings

The app `Tests/CommonSymbolsApp` asks every candidate, and every name of the table that had no
recorded size, and logs the box of the drawn pixels of each image at 17, 34 and 100 points, regular
and medium ([SymbolLookup](SymbolLookup.md), "The drawn box"). Sizes and natural sizes over the
closed domain are recorded by public probes.

## Recorded

`Tests/CommonSymbolsApp/recorded-launch.json`: of the 750 candidates the simulator gave an image for
712 and nil for 38; the column of the list says which. It gave nil for `wallet.fill` and
`code.on.square`, which left the table, and an image for every other name of the table it was asked.
The image and nil answers are held beside those of `UIKit/SymbolNames`, and the boxes in
`SymbolBoxData.swift`.

254 of the candidates with an image joined `SystemIconTable`, chosen by how commonly apps use
them: navigation, editing, media, shopping, communication, people, places, weather, time, files,
devices and status. `common-symbol-sizes.txt` lists the names of the table that had no recorded size before the size probes: the
new ones and those added earlier without one.

## Size probes

Twelve public probes of this area record the 311 names of `common-symbol-sizes.txt` over the closed
domain of [SymbolLookup](SymbolLookup.md):

- `sizes_batch_0` to `_3`: width, height, the alignment rect insets top, left, bottom and right, and
  the baseline from the bottom of `UIImage(systemName:withConfiguration:)`.
- `natural_batch_0` to `_7`: width and height of the resizable `Image(systemName:)` offered no size,
  under `.font(.system(size:weight:))` and `imageScale`: the `sizeThatFits` of a
  `UIHostingController` of the image with `fixedSize()`, offered 1000 by 1000, one controller for
  each configuration and no window (the method of `Tests/SymbolExtentApp`).

Each record is keyed `<part> <name>`, with the parts `point_17`, `point_100`, `style_sizes` and
`integer_point` in the entry order of `Sources/UIKit/SymbolSizeData.swift`. A value is one string:
entries joined by `,`, each of them whole pixels of the scale-3 image separated by spaces.
`nil` is an entry without an image and `-` a value that was not reported.

### Recorded

All twelve goldens hold every entry for the 311 names, none `nil` or `-`, and the medium regular
sizes at 17 and 100 points equal those the app logged.

The natural-size probes were recorded twice. Until commit `883a952e92` they measured the image as
laid out in a window (the method of `SwiftUI/SymbolImages/natural_size_thumb_sparkle`; goldens of
commit `3d2776a843`); now they ask `sizeThatFits`. Over all 141,816 numbers of the two recordings,
`sizeThatFits` answers one pixel more than the laid-out length exactly where that length is not a
whole number of points, and the same where it is. `speaker.wave.2.fill` of `Tests/SymbolExtentApp`,
recorded by `sizeThatFits` too, differs from the laid-out recording of the same name in the same way.

`SymbolCommonSizeData.swift` holds the sizes and `SymbolCommonNaturalSizeData.swift` the laid-out
natural sizes, those of commit `3d2776a843`; both are read like the recordings of
`UIKit/SymbolLookup`, with its rule outside the domain. The target holds a natural length that is
not whole points a hair above its pixel, so that `UIHostingController.sizeThatFits`, which rounds up
to a pixel, answers as the current goldens do, for every name with a laid-out recording. The sizes of
`SymbolAppSizeData.swift` (`speaker.wave.3.fill`) were themselves asked by `sizeThatFits` and are
held as they are. So every name of `SystemIconTable`
has a size, a natural size and a box.

Not probed: `sizeThatFits` of a resizable symbol inside a stack, a padding or a fixed frame of
another size, where the target's hair also rounds up; a recording of those would settle it.
