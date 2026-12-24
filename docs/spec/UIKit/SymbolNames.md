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

## Not probed

All candidates, until the probes of this area are recorded: whether `UIImage(systemName:)` gives an
image for each.
