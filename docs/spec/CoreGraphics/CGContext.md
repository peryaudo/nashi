<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/CGContext

Spec memo for the inventory of `CGContext`: its declaration and that of every member its
documentation page lists. It began as a baseline area (PROMPT.md §7.6) and
records declarations only. What the members do is specified and probed by the areas of the ownership
table below.

## Sources

Fetched 2026-12-18 from developer.apple.com (the JSON form of each reference page under
`https://developer.apple.com/tutorials/data/documentation/...`), at most one page per second. `C`
stands for `https://developer.apple.com/documentation/coregraphics/cgcontext`.

| Tag | Page |
|---|---|
| [C] | C, the list of members |
| [member] | the page of each member; the `url` of its entry in `api-docs/CoreGraphics.json` |
| [new] | C/init(data:width:height:bitspercomponent:bytesperrow:space:bitmapinfo:)-10b3i (`bitmapInfo: CGBitmapInfo`) |
| [newR] | C/init(data:width:height:bitspercomponent:bytesperrow:space:bitmapinfo:releasecallback:releaseinfo:)-4yzt5 (the same, with a release callback) |
| [old] | C/init(data:width:height:bitspercomponent:bytesperrow:space:bitmapinfo:)-4fkaf (`bitmapInfo: UInt32`) |
| [oldR] | C/init(data:width:height:bitspercomponent:bytesperrow:space:bitmapinfo:releasecallback:releaseinfo:)-71ea9 (the same, with a release callback) |
| [cb] | https://developer.apple.com/documentation/coregraphics/cgbitmapcontextreleasedatacallback |
| [aux] | C/auxiliaryinfo, with the pages of `init()`, `init(maximumBitDepth:)` and `maximumBitDepth` |
| [imp] | https://github.com/swiftlang/swift/blob/release/6.2/lib/ClangImporter/ClangImporter.cpp, `PlatformAvailability::treatDeprecatedAsUnavailable` (Apple's official OSS) |

## Scope

The entries of `api-docs/CoreGraphics.json` with `"area": "CoreGraphics/CGContext"`:

- `CGContext` with its conformances to `Equatable` and `Hashable` and every initializer, method and
  property [C] lists. Its entry has `"membersTranscribed": true`.
- The nested structure `CGContext.AuxiliaryInfo` with every member [aux] lists, also
  `"membersTranscribed": true`.
- The function type `CGBitmapContextReleaseDataCallback` [cb]. It is no member of the class, but [C]
  lists it and only the two initializers with a release callback use it.

Not here:

- `CGPathDrawingMode` (`CoreGraphics/Stroke`), `CGGradientDrawingOptions` (`CoreGraphics/Gradients`),
  `CGPathFillRule` (`CoreGraphics/BitmapContext`) and `CGBlendMode` (`CoreGraphics/BlendModes`), which
  [C] lists as related types. `CGInterpolationQuality`, also listed there, is
  in `CoreGraphics/ImageDrawing`. `CGTextDrawingMode` is described in
  `CoreText/LineDrawing`. `CGTextEncoding` has no entry yet: `docs/known-gaps/CoreGraphics/CGContext.md`.
- The keys of the PDF auxiliary dictionary, a collection of global constants that [C] links to.
- `Copyable`, `Escapable` and `SendableMetatype`, which [C] and [aux] list as conformances, have no
  entries, as in the other areas. `==` and `hash(into:)` have no page under either type and no entry;
  the conformance entries stand for them.

Availability is what each page states; a platform without a version on the page is left out of the
entry. [C] and [cb] give no version at all. Nine entries state iOS 26.0, which the pinned iOS 26.2
(`oracle/ORACLE_ENV.json`) has: `synchronizeAttributes()`, `contentToneMappingInfo` and the seven
of `AuxiliaryInfo`. `setEDRTargetHeadroom(_:)` and `draw(_:in:by:options:)` state iOS 18.0.

## What the declarations say

- **Two pairs of bitmap initializers.** [old] and [oldR] take the bitmap information as a `UInt32`
  and a non-optional color space, and are deprecated from iOS 27.3. [new] and [newR] take a
  `CGBitmapInfo` and an optional color space, and are not deprecated. Their pages state iOS 2.0 and
  4.0. They differ from the deprecated pair in parameter types only, so a call needs an argument
  whose static type is one or the other.
- **Overloads told apart by type.** `setFillColor(_:)` and `setStrokeColor(_:)` each take a `CGColor`
  or an `UnsafePointer<CGFloat>` to components; `convertToDeviceSpace(_:)` and
  `convertToUserSpace(_:)` each take and return a `CGPoint`, a `CGSize` or a `CGRect`.
- **Four methods named `draw`.** `draw(_:at:)` and `draw(_:in:)` take a `CGLayer`.
  `draw(_:in:byTiling:)` and `draw(_:in:by:options:)` take a `CGImage`.
- **Default arguments.** `byTiling` is `false` when left out, so a `CGImage` can be drawn with the
  spelling `draw(image, in: rect)` although [C] shows `draw(_:in:)` for a layer alone. `by` is
  `.default`; `options` after it has no default. `maximumBitDepth` of `AuxiliaryInfo` is
  `.float16Bit`. `clip(using:)` and `fillPath(using:)`,
  whose probes have goldens, default to `.winding`. No other member has a default argument.
- **Results.** `setEDRTargetHeadroom(_:)` and `draw(_:in:by:options:)` return a `Bool`; `makeImage()`
  and `path` are optional.
- **Settable properties.** `interpolationQuality`, `textMatrix`, `textPosition` and
  `contentToneMappingInfo` can be set; `maximumBitDepth` is a variable of a structure. Every other
  property is read-only. `typeID` is a class property.
- **The release callback** [cb] takes first the `releaseInfo` value given to the initializer, then
  the pointer to the bitmap memory, which it is to release; both are optional raw pointers.

## Entries without a compile probe

Twelve entries have `"compileProbe": null`. None of them is a current entry, so none needs a golden.

- Six members state iOS 27.0, later than the pinned simulator: `addStructureTreeRootChild(_:)`,
  `beginMarkedContentSequence(_:)`, `beginNonStructuralMarkedContentSequence(_:)`,
  `beginObjectReference()`, `endMarkedContentSequence()` and `endObjectReference()`.
- Six text members are deprecated from iOS 7.0: `selectFont(name:size:textEncoding:)`,
  `showGlyphs(g:count:)`, `showGlyphsAtPoint(x:y:glyphs:count:)`,
  `showGlyphsWithAdvances(glyphs:advances:count:)`, `showText(string:length:)` and
  `showTextAtPoint(x:y:string:length:)`. For iOS the Swift importer treats a C declaration
  deprecated in version 7 or earlier as unavailable [imp], so Swift code cannot call them.

## Compile probes

- The entries moved here from `CoreGraphics/BitmapContext`, `EdgeCoverage`, `Stroke`, `Gradients`
  and `BlendModes` keep the compile probes of those areas, which have goldens. The three public
  probes `compile_CGContext_beginTransparencyLayer_auxiliaryInfo`,
  `compile_CGContext_beginTransparencyLayer_in_auxiliaryInfo` and
  `compile_CGContext_endTransparencyLayer` under `CoreGraphics/CGContext/` are second copies of
  the transparency layer compile probes in `BlendModes`, which their entries name. No entry names
  these three copies, which also have goldens.
- Every other entry with a `compileProbe` names one under `CoreGraphics/CGContext/`. Overloads are
  told apart by a suffix: `_point`, `_size`, `_rect`; `_components`, `_cmyk`; `_layer_at`,
  `_layer_in`, `_image_in_byTiling`, `_image_in_by_options`; `_bitmapInfo`, `_uint32`. The three
  conformances of `AuxiliaryInfo` share `compile_conformances_CGContext_AuxiliaryInfo`.
- A probe refers to the member with its full types (a closure of a stated function type, or a key
  path) and calls nothing. A settable property needs a writable key path. The entries from
  iOS 18.0 and 26.0 may need an availability condition.

## Oracle answers to the declaration questions

The following public goldens under `conformance/goldens/CoreGraphics/CGContext/` each record
`compiles: true` for the pinned Xcode 26.3 SDK.

- U1. Both bitmap initializers [new] and [newR] are declared: the goldens of
  `compile_CGContext_init_data_bitmapInfo` and `compile_CGContext_init_data_release_bitmapInfo`
  confirm references typed with `CGColorSpace?` and `CGBitmapInfo`. Their entries retain the
  documented availability and compile probes.
- U2. Both image drawing methods accept the documented omitted argument. The goldens of
  `compile_CGContext_draw_image_in_byTiling` and `compile_CGContext_draw_image_in_by_options`
  confirm that `draw(image, in: rect)` and `draw(image, in: rect, options: nil)` compile.
  The argument values themselves come from [member].
- U3. Both component color overloads are declared. The goldens of
  `compile_CGContext_setFillColor_components` and `compile_CGContext_setStrokeColor_components`
  confirm references typed with `UnsafePointer<CGFloat>`.

## Unspecified

- U2 (remaining). The golden of `compile_CGContext_AuxiliaryInfo_init_maximumBitDepth` records
  `compiles: true` for both the typed initializer reference and `AuxiliaryInfo()`. The latter
  can resolve to the separate `init()`, so the default of `maximumBitDepth` remains unverified.

## Not probed

No behavior of any member is probed here. The area that owns it, of those in `BACKLOG.md` or landed:

| Members | Behavior |
|---|---|
| bitmap creation and properties, fill color, `setAlpha(_:)`, `setBlendMode(_:)`, rectangles and ellipses, the state stack, the CTM, path and rectangle clips, the basic path members | `CoreGraphics/BitmapContext` |
| `setShouldAntialias(_:)`, `setAllowsAntialiasing(_:)` | `CoreGraphics/EdgeCoverage` |
| stroke color, line attributes, `strokePath()`, `stroke…`, `drawPath(using:)` | `CoreGraphics/Stroke` |
| `drawLinearGradient`, `drawRadialGradient` | `CoreGraphics/Gradients` |
| `drawShading(_:)` | `CoreGraphics/Shading` |
| `setFillPattern`, `setStrokePattern`, `setPatternPhase(_:)`, `setFillColorSpace(_:)`, `setStrokeColorSpace(_:)` | `CoreGraphics/Patterns` |
| `setShadow` | `CoreGraphics/Shadows` |
| transparency layers, the other blend modes | `CoreGraphics/BlendModes` |
| `makeImage()` | `CoreGraphics/CGImage` |
| `draw(_:in:byTiling:)`, `interpolationQuality` | `CoreGraphics/ImageDrawing` |
| `clip(to:mask:)` | `CoreGraphics/ClipMasks` |
| the initializers with a release callback; curves, arcs, `addLines(between:)`, `addRects(_:)`; `path`, `boundingBoxOfPath`, `currentPointOfPath`, `pathContains(_:mode:)`, `replacePathWithStrokedPath()`; the conversions between user and device space and `userSpaceToDeviceSpaceTransform`; the component and CMYK colors; `setFlatness(_:)`, `setRenderingIntent(_:)`, `flush()`, `synchronize()`, `typeID` | none |
| `draw(_:at:)`, `draw(_:in:)` of a `CGLayer` | `CoreGraphics/LayersAndConsumers` |
| text and fonts; PDF contexts and pages; tone mapping, `AuxiliaryInfo`, `synchronizeAttributes()`, `setEDRTargetHeadroom(_:)` | none |

On the target, a declared member that no area implements ends the process with `nashiUnimplemented`,
as does the initializer with a `CGBitmapInfo` when `space` is nil, unless it asks for an 8-bit
alpha-only bitmap; that context has no color space, and its image is a mask
(`UIKit/UIImage/encode_format_alpha_only`). With a color space it is the `UInt32` initializer. `typeID` is the number `CFGetTypeID` answers for a
context ([Basics.md](../CoreFoundation/Basics.md)); only equality means anything.

Not settled by any probe of this area:

- Whether the pinned SDK rejects a call of the six text members deprecated in iOS 7.0. A probe that
  calls one would build only if [imp] did not apply, so it could leave no golden when it does.
- The default value of `maximumBitDepth`. Reading it back from a value made with an explicitly
  omitted argument cannot be told from `init()`; only the page states it.
