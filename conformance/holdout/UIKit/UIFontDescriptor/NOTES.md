<!-- SPDX-License-Identifier: Apache-2.0 -->
# Holdout notes: UIKit/UIFontDescriptor

Two holdout probes cannot pass on the target and are left unedited, since each has a golden.

- `crimson_sail_horizon`: its `regular` record asks a face without name or family, which the simulator answers from
  its installed fonts. `pewter_weathervane_gust` asks its `familyAgain` record again, and the attributes and point
  size of the face-only result.
- `thistle_down_breeze`: it makes its first font with `UIFont.italicSystemFont(ofSize:)`, which the target does not
  implement. `russet_barn_rafters` asks its footnote and thin records again, and an italic system font made by traits.
