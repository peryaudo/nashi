<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/SymbolNames

Which string literals of the apps of `apps/` are names of Apple's system icons, as the simulator
answers `UIImage(systemName:)`
(https://developer.apple.com/documentation/uikit/uiimage/init(systemname:), read 2026-12-23).

## Candidates

`symbol-name-literals.tsv` holds, after its license line, one candidate per line: the literal, a
tab, and how often it is written.

- A candidate is the value of a string literal without interpolation in a `.swift` file below
  `apps/<name>/src`, read with swift-syntax (so none from a comment), outside `.git` and
  `.build`, that is one or more runs of the letters a to z and the digits, joined by single periods.
- The 20 public apps at the pins of `apps/PINS.json` give every line and count, but for the five
  names that `docs/human-app.md` states as the private app's names without an icon. Those are
  counted in that app. No other literal of the private app is taken from it (PROMPT.md §9.2).
- A candidate is not yet known to be a name. Only the oracle's answer makes it one.

## Probes

The public probes `asking_literals_part_one` to `asking_literals_part_ten` ask about every
candidate, in the order of the file, each about a contiguous tenth of it (1,393 or 1,394 lines).
Each records `asked`, the number of names it asked, and `with_image`, those of them for which
`UIImage(systemName:)` gave an image; every other name of its tenth gave `nil`. No size or drawing
is recorded. Holdout samples ask the same about two further selections of the same lines.

## Recorded

The ten public probes `asking_literals_part_one` to `asking_literals_part_ten` record an image for
754 of the 13,933 candidates and nil for the other 13,179 (`with_image` of each). The target holds
both lists, taken whole (`Sources/UIKit/SymbolNameData.swift`, ADR-0332). Among the names Apple does
not have are `wallet.fill`, `code.on.square`, `nsfw` and `dot`.

## Not probed

- Names not written as a literal in the apps: `UIImage(systemName:)` of any other string.
