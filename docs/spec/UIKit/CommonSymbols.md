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
devices and status. The names whose sizes are still to record are listed in `common-symbol-sizes.txt`.
