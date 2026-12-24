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

## The domain suffixes in the probes

The names written in the probes include entries of
`BrowserKit/Sources/Common/Constants/EffectiveTLDNames.swift` of
https://github.com/mozilla-mobile/firefox-ios (MPL-2.0; unmodified copy and license in
`ThirdParty/effective-tld-names`). The `SPDX-License-Identifier` line of those probes does not
relicense these entries. The probes serve test comparison only and are no part of the product,
for which PROMPT.md §2.2 item 9 admits common open-source material under any license.

A probe cannot take the entries from the vendored file instead. The oracle receives no
`ThirdParty` directory (`SYNCED` of `harness/oracle-daemon`), builds no file but the probes, the
host and ProbeKit, and a copy of the list in ProbeKit would fail `tools/lint-integrity`, which
requires Nashi's Apache-2.0 header of every Swift file there. Sending and building the vendored
file needs a change of the harness.

## Not probed

- Names not written as a literal in the apps: `UIImage(systemName:)` of any other string.
