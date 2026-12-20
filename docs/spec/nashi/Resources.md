<!-- SPDX-License-Identifier: Apache-2.0 -->
# Nashi built resource format, version 1

`nashi build` processes SwiftPM `.process` resource declarations naming an
`.xcassets` directory or an `.xcstrings` file. The same resource compilation
function accepts the paths produced by the Xcode project plan (see
`docs/spec/nashi/XcodeProjReader.md`). Xcode target compilation is a subsequent
item. Resources are written to the staged app bundle before publishing it.

This is Nashi's bundle representation. The producer is `compile_resources` in
`nashi`. The resource lookup test in `Tests/NashiBuildTests/test_build.py`
consumes it through UIKit's named color lookup and Foundation's localized string
lookup.

- `NashiColors/<name>.plist` is a binary property list with `colorSpace` (the
  identifier `srgb`) and `components` (four real numbers in red,
  green, blue, alpha order, each in 0...1). A color set with an unassigned
  universal slot has no output. The supported input is a single universal
  color, with decimal or hexadecimal byte components. Other variants and spaces
  are diagnosed, including Display P3 until the CoreGraphics color space is
  implemented.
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

## Public API coverage and remaining gaps

The resource compiler's format and build tests are Nashi-specific.
The integration test reads the color through `UIColor(named:)`, which decodes
the record in the main bundle and constructs an sRGB color. It uses a localized
format key followed by
`String.localizedStringWithFormat` to check argument substitution.

The declaration of `UIColor.init(named:)` is documented at
https://developer.apple.com/documentation/uikit/uicolor/init(named:). Its
compile and missing-name probes are in UIKit/UIColor. A successful lookup needs
a compiled color asset in the oracle host's main bundle. The oracle's current
Swift-only host build has no asset-catalog compilation or resource fixture
input (`oracle/OracleHost/run.py`, `build_host`). A positive universal sRGB
lookup requires that facility before it can be observed on both platforms.
The successful named-color result remains unverified against the oracle and
is tracked in `docs/known-gaps/nashi/Resources.md`.

Apple documents interpolated localized values at
https://developer.apple.com/documentation/swift/string/localizationvalue.
`Foundation/LocalizedStrings/string_interpolated_translation` uses the
documented literal syntax with a String and an Int, a table with positional
arguments in reverse order, and an explicit formatting locale. The returned
string distinguishes a successful translated lookup with substitution from
fallback to the development string. The overload declarations for interpolation
are still missing from Apple's documentation (see the LocalizedStrings memo).
The oracle golden for `string_interpolated_translation` records `7 tickets for
Mina`. The interpolation overloads
remain the responsibility of their declaring areas. Resource integration uses
a plain localized format key and formats the result afterwards.

The Xcode project plan continues to describe its resource paths for the
subsequent Xcode build item.
