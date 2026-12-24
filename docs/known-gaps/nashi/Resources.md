<!-- SPDX-License-Identifier: Apache-2.0 -->
# Built resources

- Interpolation overloads for localization types belong to their declaring
  areas. Resource integration uses a plain localized format key and formats
  the returned string afterwards. See `docs/spec/Foundation/LocalizedStrings.md`
  for the outstanding interpolation declarations.
- Review finding open, not verified against the oracle: `Sources/UIKit/UIColor.swift`:56: On a `UIColor(named:)` color whose set has a dark variant: `cgColor` and `set()` under dark current traits (the target uses the Any value), and `getRed(_:green:blue:alpha:)`, `getWhite(_:alpha:)`, `getHue(_:saturation:brightness:alpha:)` and `withAlphaComponent(_:)` (the target traps).
- Review finding open, not verified against the oracle: `Sources/UIKit/UIColor.swift`:56: `isEqual(_:)` and `hash` of two `UIColor(named:)` results for the same name, for a color set with a dark variant (the target answers unequal).
- Kinds of resource that Xcode compiles or converts (storyboards, nibs, Core Data models, `.strings`
  files of an Xcode target, `.bundle` directories) and suffixes not in `COPIED_SUFFIXES` of `nashi`
  stop the build with a diagnostic. A SwiftPM `.process` declaration still takes only `.xcassets`,
  `.xcstrings` and `.png`.
