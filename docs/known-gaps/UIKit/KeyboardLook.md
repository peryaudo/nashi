<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: UIKit/KeyboardLook

While a keyboard is up, the picture of the screen (`nashi screenshot`) shows one of Nashi's own look (ADR-0301) over the
335 points at the bottom of the screen. It exists in that picture alone. The area has no probes; unit tests hold it.

- A tap on a drawn key types nothing: taps reach the app's content under the keyboard.
- One layout: lowercase Latin letters with shift, delete, `123`, space and return. `keyboardType`, `returnKeyType`,
  `keyboardAppearance` and the language change nothing, and there is no suggestion bar, emoji or dictation key.
- Shift and return are words, since the icon table has no mark for them.
- Light or dark follows the key window's style, not the focused view's.
- It appears and goes without animation.
- The height on another screen size or orientation is not observed (docs/spec/SwiftUI/KeyboardSafeArea.md).
