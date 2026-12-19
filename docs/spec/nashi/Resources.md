<!-- SPDX-License-Identifier: Apache-2.0 -->
# Nashi built resource format, version 1

`nashi build` processes SwiftPM `.process` resource declarations naming an
`.xcassets` directory or an `.xcstrings` file. The same resource compilation
function accepts the paths produced by the Xcode project plan (see
`docs/spec/nashi/XcodeProjReader.md`). Xcode target compilation is a subsequent
item. Resources are written to the staged app bundle before publishing it.

This is Nashi's bundle representation. The producer is `compile_resources` in
`nashi`. The resource lookup test in `Tests/NashiBuildTests/test_build.py`
consumes it using Foundation's existing Bundle and property-list APIs.

- `NashiColors/<name>.plist` is a binary property list with `colorSpace` (the
  identifier `srgb` or `display-p3`) and `components` (four real numbers in red,
  green, blue, alpha order, each in 0...1). A color set with an unassigned
  universal slot has no output. The supported input is a single universal
  color, with decimal or hexadecimal byte components. Other variants and
  spaces are diagnosed.
- `NashiAppIcons/<name>/Contents.plist` holds the app icon set metadata as a
  binary property list. Referenced PNG files are copied beside it using their
  original names, once per filename. Unassigned icon slots have no image.
- `<language>.lproj/<catalog-name>.strings` is a binary property list mapping
  string keys to string values. Version 1.0 string catalogs with simple
  `stringUnit` localizations are supported. An entry without a source-language
  translation uses the key in the source-language table. Placeholder strings
  are retained verbatim for Foundation's format handling. Catalogs must agree
  on their source language, which supplies `CFBundleDevelopmentRegion` when
  the app does not specify one. Foundation's `Bundle` already reads this table
  format (see `docs/spec/Foundation/LocalizedStrings.md`).

Unsupported asset and catalog kinds, including plural variations and
substitutions, fail with a diagnostic naming the path and kind. Duplicate JSON
keys and duplicate output paths fail. A failed resource compilation leaves the
previous published bundle intact.

## Not probed

The resource compiler's format and build tests are Nashi-specific. The public
API inventory currently excludes named `UIColor` initializers (see
`docs/known-gaps.md`, UIKit/UIColor), and the public `String.LocalizationValue`
interpolation witness is unavailable (see `docs/spec/Foundation/LocalizedStrings.md`).
The integration test reads the color record via Bundle and constructs a UIColor
using its components. It uses a localized format key followed by
`String.localizedStringWithFormat` to check argument substitution. Public API
observations for a named color in a built asset catalog and for an interpolated
localization literal are still needed to connect those APIs to the compiled
resources. The Xcode project plan continues to describe its resource paths for
the subsequent Xcode build item.
