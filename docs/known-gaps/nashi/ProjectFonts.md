<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: nashi/ProjectFonts

A `UILabel` that an app makes itself draws nothing in the picture of the
screen, with the fonts staged: only labels that Nashi's own parts configure
draw. The area `UIKit/UILabel` holds it. `test_project_fonts.py` therefore
draws its text with SwiftUI's `Text`.

`make check` does not run the Python tests of `Tests/NashiBuildTests`, this
one included.
