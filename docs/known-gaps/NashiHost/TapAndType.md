<!-- SPDX-License-Identifier: Apache-2.0 -->
# NashiHost/TapAndType

- `@e` references await `nashi ui`. Identifier and label selectors work on
  explicit provider trees carrying those fields; UIKit accessibility metadata
  is not implemented yet.
- `--long` holds a finger down on the session's clock; only UIKit apps take it
  (an explicit host server rejects it), and UIKit declares no long-press
  recognizer yet. `--count` above one awaits multi-tap delivery and recognition
  and reports unimplemented with exit code 4 before sending input.
- `type --submit` awaits return-key delivery and reports unimplemented with exit
  code 4 before changing focus or sending text. Input commands do not yet
  advance a virtual clock to settle animations and timers.
- Actual UIKit touch and keyboard delivery on the oracle awaits scenario
  verification, as documented in the TouchEvents and TextInput memos.
