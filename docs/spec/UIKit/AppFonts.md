<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/AppFonts

Spec memo for the fonts an app names under `UIAppFonts` in its `Info.plist`.

## Documented behavior

- D1. `UIAppFonts` is an array of font file names, with their extensions, of files in the app's bundle, which
  the system loads at run time.
  https://developer.apple.com/documentation/bundleresources/information-property-list/uiappfonts
- D2. A font named there is used like a system font, by the font's name, which is seldom the file's name.
  A font file that the key does not name is not available. TrueType (`.ttf`) and OpenType (`.otf`) files can
  be added, as members of the app target.
  https://developer.apple.com/documentation/uikit/adding-a-custom-font-to-your-app

## Nashi's rule

- R1. The fonts are there before any code of the app can ask for one. `UIFont(name:size:)`,
  `CTFontCreateWithName`, SwiftUI's `Font.custom(_:fixedSize:)` and `CTFontManagerRegisterFontsForURL` share
  one registry, and its first use registers the entries of `UIAppFonts` of the main bundle. Registering one
  of those files again therefore fails as for any registered face.
- R2. An entry is a path from the bundle's resource directory: `Fonts/A.ttf` names the file in `Fonts`, and
  `A.ttf` only a file at the root. No other directory is searched.
- R3. An entry that names no readable font file registers nothing, and the other entries are registered.

The faces are then matched by name as in [LineMeasure](../CoreText/LineMeasure.md) D1 and
[UIFontTextStyles](UIFontTextStyles.md).

## What the built bundle holds

`nashi build` of an Xcode project copies a font file of the resources to the bundle's root, and a folder
reference with its name and contents ([Resources](../nashi/Resources.md)), as the app's `UIAppFonts` entries
expect.

## Observation

`Tests/AppFontsApp` names, in this order, a Liberation Sans face at the bundle's root, one in the folder
`Fonts`, a BIZ UDGothic face the bundle does not hold, and one that is in `Fonts` and named without it (all
OFL 1.1, with their license files). From `App.init` it logs what `UIFont(name:size:)` and
`CTFontCreateWithName` give for each name, with the width of one string at size 20, and whether registering
the root file again succeeds; from its first screen it logs the width of a `Text` in `Font.custom` of each
name `UIFont` finds, and for another name whether it is as wide as with a name no font has.
`Tests/NashiBuildTests/test_build.py` compares the target's log with the oracle's recording,
`Tests/AppFontsApp/recorded-launch.json`.

For these four names, the recording shows that the face at the root and the one in `Fonts` are found by
`UIFont` and `CTFontCreateWithName` from `App.init` on, that the file the bundle does not hold and the one named
without its folder are not, and that registering the root file again fails. `Font.custom` with the face in
`Fonts` is 164.666667 wide, and shows the other two names as it shows a name no font has. The target's log is
the same, line for line.

The width of `Font.custom` with `LiberationSans`, 151.333333, does not show that SwiftUI uses that face: a
first recording, of the app before it logged the width of every face `UIFont` finds, showed this `Text` as
wide as one in a name no font has, for this string at size 20. So what SwiftUI shows for an unknown name may
have the advances of that face; Nashi uses the system font, and this area does not settle it
([Text](../SwiftUI/Text.md) F6).

## Not probed

- The rest of R3: whether an entry that follows one naming no readable font file is registered, as Nashi does.
  Both such entries of the app are the last ones. A launch of an app that names a missing file before one the
  bundle holds would settle it.
- An entry that is not a string, a value that is not an array, an entry with `..` or an absolute path, and an
  entry that differs from the file only in case. Nashi ignores what is not a string and an entry with `..`,
  reads an absolute path below the resource directory, and follows the file system for case. A launch of an
  app with such entries, on a device for case, would settle them.
- Two named files that hold faces with one PostScript name (Nashi keeps the earlier), and a collection
  (`.ttc`) file (Nashi takes its first face). A launch of an app with them would settle it.
- `UIFont.familyNames` and `fontNames(forFamilyName:)` for an app's fonts: they list the registry of R1
  ([UIFontDescriptor](UIFontDescriptor.md), P22). A launch that logs them would settle it.
