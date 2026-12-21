<!-- SPDX-License-Identifier: Apache-2.0 -->
# NashiHost/TapAndType

- `@e` references await `nashi ui`. Identifier and label selectors work on
  explicit provider trees carrying those fields; UIKit accessibility metadata
  is not implemented yet.
- `--long` awaits timed touch delivery and long-press recognition. `--count`
  above one awaits multi-tap delivery and recognition. Both report unimplemented
  with exit code 4 before sending input.
- `type --submit` awaits return-key delivery and reports unimplemented with exit
  code 4 before changing focus or sending text. Input commands do not yet
  advance a virtual clock to settle animations and timers.
- Actual UIKit touch and keyboard delivery on the oracle awaits scenario
  verification, as documented in the TouchEvents and TextInput memos.
