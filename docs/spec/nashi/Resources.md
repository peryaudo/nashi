<!-- SPDX-License-Identifier: Apache-2.0 -->
# Nashi built resource format, version 2

`nashi run` takes a directory with a package manifest or with an Xcode
project. `nashi build` processes SwiftPM `.process` resource declarations naming an
`.xcassets` directory, an `.xcstrings` file or a `.png` file. The same resource compilation
function accepts the paths produced by the Xcode project plan (see
`docs/spec/nashi/XcodeProjReader.md`), as an Xcode target's build does.
Resources are written to the staged app bundle before publishing it.

A plain file among an Xcode target's resources is copied to the
bundle's root, wherever it lies in the project; one that lies directly in an
`.lproj` directory goes into a directory of that name. So do the files of an
`.lproj` directory that a project names as one resource; its hidden files are
left out, and a directory in it, or no file at all, fails. A folder reference is
copied with its name and everything in it, hidden files too. Plain files are
those without a suffix, fonts, and the data, text, image, audio and video
suffixes listed in `COPIED_SUFFIXES` of `nashi`. A kind Xcode compiles or
converts (storyboards, `.strings`, Core Data models, ...) and a suffix that is
not listed fail, as do a loose `Info.plist` and a `.bundle`. Entries that are
not regular files or directories, two names that differ only in case, and a
name already taken at its place (by another resource, `Info.plist`, Nashi's own
directories or the executable) fail. A `.plist` file is written in binary
form, with its keys in the file's order; one that cannot be read fails. Every
other plain file, and what a folder reference holds, is copied unchanged. A `project.yml` source marked `optional`
whose path does not exist is skipped (`docs/spec/nashi/XcodeGenProject.md`).

The oracle's recording of the test app `Tests/ResourceKindsApp`
(`Tests/ResourceKindsApp/recorded-launch.json`), whose lines the target's launch
log equals, shows: the files are at the bundle's root and not under their
project directories; a localized file is in its `.lproj` directory; a folder
reference keeps its name and inner paths; no catalog is in the bundle; a
`.plist` file begins `bplist` (54 bytes for the app's one-key list) while the
JSON, text, CSV and JPEG files and a PNG inside the folder reference keep their
length and first bytes.

Every build, of a package or of a project, also stages the default faces and
their licenses into `.nashi-system-fonts` and `.nashi-fallback-fonts` of the
bundle, and the faces for iOS fonts asked for by name into `.nashi-named-fonts` (`stage_fonts` of `nashi`, ADR-0271, ADR-0329), so that an app draws text with no
font variable set. `Tests/NashiBuildTests/test_project_fonts.py` checks this for
a project description and an Xcode project.

This is Nashi's bundle representation. The producer is `compile_resources` in
`nashi`. The resource lookup test in `Tests/NashiBuildTests/test_build.py`
consumes it through UIKit's named color lookup and Foundation's localized string
lookup.

- `NashiColors/<name>.plist` is a binary property list with `colorSpace` (the
  identifier `srgb`) and `components` (four real numbers in red, green, blue,
  alpha order, each in 0...1). A color set with a dark appearance adds `dark`,
  a dictionary with the same two keys. The input is a color set whose universal
  entries are one without appearance ("Any") and optionally one with the
  `luminosity` appearance `dark`, as laid out in
  https://developer.apple.com/library/archive/documentation/Xcode/Reference/xcode_ref-Asset_Catalog_Format/
  with decimal or hexadecimal byte components. A color set whose only entry is
  unassigned has no output. Other variants, a dark color without an Any color,
  and other spaces are diagnosed, including Display P3 until the CoreGraphics
  color space is implemented.
- `NashiImages/<name>.plist` describes an image set as a binary property list:
  `renderingIntent` (`automatic`, `original` or `template`) and `images`, each with `scale` (1, 2
  or 3), `appearance` (`any`, `light` or `dark`) and `filename`. A variant of the catalog that
  names no scale is stored with scale 1; it must be the only variant of its appearance. The files are copied to
  `NashiImages/<name>.imageset/`. `<name>` is the set's name after the names of the enclosing
  folders that provide a namespace, joined by `/`. A set of no file has no output. Supported are
  the `universal` idiom, PNG and JPEG files whose first bytes state that format, and the
  `luminosity` appearance; every other key, value or file kind is diagnosed. UIKit's lookup is in
  `docs/spec/UIKit/UIImage.md`, "Images of the app's bundle".
- A folder of a catalog is a directory without a suffix; its `Contents.json` is optional and may
  state `provides-namespace`. Color sets and app icon sets are compiled from folders without a
  namespace and diagnosed inside one.
- A loose `.png` file is copied to the root of the bundle under its own name. A name with `~`
  (a device's image) is diagnosed.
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

Not probed, for plain files and images: a converted form of a loose `.png`, a
`.plist` inside a folder reference or an `.xcprivacy` file (an app comparing
their bytes), the key order of a binary property list, two files of
one name in different directories of the project, a suffix in upper case, a
localized folder reference, and an image set holding an unscaled variant beside
a scaled one of the same appearance (diagnosed here).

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
compile and missing-name probes are in UIKit/UIColor. A successful lookup is
observed by the test app `Tests/NamedColorApp`, whose asset catalog holds a
color set without appearance variants and one with a dark variant. It logs at
launch, for light and dark traits, the color space and components of each, and
the result for a name the catalog does not have; `nashi build` builds the same
source for the target. The probes' host has no asset catalog.

The oracle's recording (`Tests/NamedColorApp/recorded-launch.json`) shows, for
both color sets, the color space `kCGColorSpaceSRGB` and the components the
catalog states at six decimals, whether written as decimals or bytes: the set
without a variant gives the same color for light and dark traits, the set with a
dark variant gives its Any value for light and its dark value for dark traits,
and the name the catalog does not have gives nil. `nashi build` of the same
source logs the same lines on the target, where a set with a dark variant is a
dynamic color with the limits stated in `docs/spec/UIKit/UIColor.md`.

Not probed: a name that differs only in case (the target's answer depends on
the file system), color spaces other than sRGB, component values outside
0...1, Light and high-contrast variants, idiom-specific entries, color sets in
folders that provide a namespace, and `UIColor(named:in:compatibleWith:)`. An
app with color sets for these, launched on the oracle, would settle them.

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
