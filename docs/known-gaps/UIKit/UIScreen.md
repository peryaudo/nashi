<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: UIKit/UIScreen

- Review finding open, not verified against the oracle: `Sources/UIKit/UIScreen.swift`:19: `UIScreen.traitCollection` has
  an `api-docs` entry with no compile probe. Unobserved: that `UIScreen.main.traitCollection` compiles, and its
  `userInterfaceStyle` while a key window has `overrideUserInterfaceStyle = .dark`. The target answers the device's
  style there.
