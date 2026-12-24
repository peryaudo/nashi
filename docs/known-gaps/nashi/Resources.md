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
- Review finding open, not verified against the oracle: `nashi`:1598: A `.png` file of an Xcode target lying in an `.lproj` directory, alone or under one name in several languages: the target writes it at the bundle's root, not in the language's directory.
- Review finding open, not verified against the oracle: `nashi`:1583: A `.plist` resource written in the old-style (OpenStep) text form: the target stops the build as malformed; what Xcode puts into the bundle is not recorded.
