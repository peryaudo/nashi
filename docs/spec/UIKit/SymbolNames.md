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
- A literal that is written only once, as an entry of the MPL-2.0 list of domain suffixes of
  `apps/firefox-ios` (`ThirdParty/effective-tld-names`), and for which the oracle gave nil, is a
  candidate without a line here: 7,794 of the 13,933 candidates. The list holds them.
- A candidate is not yet known to be a name. Only the oracle's answer makes it one.

## Probes

The public probes `asking_literals_part_one` to `asking_literals_part_ten` ask about every
candidate, those without a line included, each about a tenth of them (1,393 or 1,394 names).
Each records `asked`, the number of names it asked, and `with_image`, those of them for which
`UIImage(systemName:)` gave an image; every other name of its tenth gave `nil`. No size or drawing
is recorded. Holdout samples ask the same about two further selections of the same lines.

## Recorded

The ten public probes `asking_literals_part_one` to `asking_literals_part_ten` record an image for
754 of the 13,933 candidates and nil for the other 13,179 (`with_image` of each). The target holds
all these answers (ADR-0332): the names with an image and 5,155 of the others in
`Sources/UIKit/SymbolNameData.swift`; the other 8,024 are entries of
`ThirdParty/effective-tld-names`, which the target reads. Every entry of that list made of runs of
a to z and digits joined by periods was a candidate. Among the names Apple does
not have are `wallet.fill`, `code.on.square`, `nsfw` and `dot`.

## Not probed

- Names not written as a literal in the apps: `UIImage(systemName:)` of any other string.
