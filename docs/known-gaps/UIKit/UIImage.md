<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/UIImage

`UIKit/UIImage` covers images made at run time from a `CGImage` or from PNG and JPEG data. The
members and conformances below are named on
https://developer.apple.com/documentation/uikit/uiimage (read 2026-12-19 and 2026-12-20).
The class inventory now has oracle goldens for these compile probes. Their runtime behavior
remains outside the M6 construction slice.

- Asset catalogs: `init(resource:)`. An image's asset holds none of the variants of its image
  set, and using it traps; `UIImageAsset` registers by appearance alone (memo, "Image assets and
  identification"). The by-name initializers find image sets
  and PNG files (memo, "Images of the app's bundle"). Still missing: symbol sets, other idioms,
  gamuts and appearances, vector and single-scale images; `init(named:in:with:)` with a
  configuration and lookups on a subclass trap. The target's lookup without traits is always
  light, and a `UIImageView` under a dark style keeps the image it was given.
- System symbols: see [SymbolLookup](SymbolLookup.md). `init(systemName:variableValue:configuration:)`,
  `init(named:in:variableValue:configuration:)` and the standard images `add`, `remove`,
  `actions`, `checkmark` and `strokedCheckmark` are missing, as are `traitCollection` and the
  coding of configurations.
- Core Image: `init(ciImage:)`, `init(ciImage:scale:orientation:)`, `ciImage`.
- Animations: `animatedImageNamed(_:duration:)`,
  `animatedResizableImageNamed(_:capInsets:duration:)`,
  `animatedResizableImageNamed(_:capInsets:resizingMode:duration:)`.
- Image readers: `UIImageReader`.
- Dynamic range: `imageRestrictedToStandardDynamicRange()` and `heicData()`, whose
  codec falls under PROMPT.md §2.3a.
- Deprecated: `stretchableImage(withLeftCapWidth:topCapHeight:)`, `leftCapWidth`, `topCapHeight`.
- Renamed spellings listed under "Initializers": `init(CGImage:)`, `init(CGImage:scale:orientation:)`,
  `init(CIImage:)`, `init(CIImage:scale:orientation:)` (two pages each),
  `init(named:inBundle:compatibleWithTraitCollection:)`, `init(named:inBundle:withConfiguration:)`.
- Archives and item providers: `init(coder:)` and the conformances `NSCoding`, `NSSecureCoding`,
  `NSItemProviderReading`, `NSItemProviderWriting`.
- Open, not verified against the oracle: `accessibilityIdentifier` and `imageAsset` of the
  images of an asset catalog (no probe host holds one), and `UIImageAsset` under
  `UIImage.Configuration` and other traits.
- `identifier_unwritten_button` (the oracle records `nil` for both buttons) waits for `UIButton`, a type
  the target does not declare.
- Other conformances: `SendableMetatype`, `Copyable`, `Escapable`.

`AttachableAsImage` is listed by Apple, but its Testing protocol requires Swift 6.3 and Xcode 26.4
(https://developer.apple.com/documentation/testing/attachableasimage). The oracle is pinned to
Xcode 26.3 and Swift 6.2.4, so it cannot verify this conformance. The class inventory omits this
conformance until the oracle supports it, as for CGImage in `docs/spec/CoreGraphics/CGImageInventory.md`.

The newly listed `UIImageReader` has a type compile probe; its member inventory remains open.
`UIImage.SymbolConfiguration` is in `UIKit/SymbolLookup`. `UIImage.Configuration` and `UIImage.DynamicRange` are covered by
`UIKit/UITraitCollection`.
The two asynchronous preparation forms are also transcribed and probed. Oracle request
`001797767881306-45606a48` rejected all six alternate initializer spellings as renamed. Their entries
were removed and their probes repaired to reference the current initializer signatures directly.

These six public compile probes remain failing because their signature types are
missing. They remain unskipped and unedited.

- `compile_UIImage_ciImage` — CoreImage's CIImage.
- `compile_UIImage_init_ciImage` — CoreImage's CIImage.
- `compile_UIImage_init_ciImage_scale_orientation` — CoreImage's CIImage.
- `compile_UIImage_init_CIImage_legacy` — CoreImage's CIImage.
- `compile_UIImage_init_CIImage_scale_orientation_legacy` — CoreImage's CIImage.
- `compile_UIImage_init_resource` — DeveloperToolsSupport's ImageResource.

The Foundation reading, writing and coding protocols are available, and UIImage declares their
required witnesses. `compile_UIImage_conforms_JournalingSuggestionAsset` passes by recording the
absence of the JournalingSuggestions module, also observed in oracle request
`001797767881306-45606a48`. The conformance has no current inventory entry.

`UIEdgeInsets` (https://developer.apple.com/documentation/uikit/uiedgeinsets), the type of `capInsets` and
`alignmentRectInsets`, is owned by `UIKit/UIScrollView`, which transcribes and declares it.

## M6 target slice

The target implements the construction, attribute, resizing, tint copy, drawing and encoding APIs,
the last by `ImageIO`'s writer. The public probes below are unedited and unskipped. The target judge
(`make conform FILTER=UIKit/UIImage`) reported `public 282/302 PASS (19 FAIL, 1 TRAP)`. IDs are
relative to `UIKit/UIImage/`. Besides the six compile probes and `identifier_unwritten_button` above, these remain.

### One sample of a stretched part is between two source pixels

`caps_scaled_axes`, record `vertical_3_2.0`, seventh sample (128, 181) of a `right` image of
scale 2: the oracle records red 0.427451, the pure color of the next band; the target gives
0.415686, a blend of the two bands. The target's band boundary lies at y=180, inside the oracle's
interval 160–181, and its filter of an enlarged image reaches 1.5 pixels past it. The goldens do
not say how a stretched part is filtered. Every other sample of the probe matches.

### A PNG cut inside its data draws opaque

`invalid_data_cut_png`: the oracle records a 40×24 image whose drawing leaves all six samples
transparent. The target gives the same attributes and draws the four quadrants opaque: its
decoder recovers the rows from the first half of this file. The goldens do not say which part of
a cut file the simulator keeps when drawing, and the decoder belongs to `ImageIO/ImageSource`
(its U32).

### Encoded data differs

The depth and color type of every PNG agree; the chunk lists differ. `iDOT` is a chunk of Apple's
whose contents no source allowed here describes, and the number of `IDAT` chunks goes with it. No
golden records the bytes of an `iCCP` chunk.

| Probe | Oracle's chunks | Target's chunks |
|---|---|---|
| `png_header` | `IHDR,sRGB,eXIf,pHYs,iDOT,IDAT,IDAT,IEND` | `IHDR,sRGB,eXIf,pHYs,IDAT,IEND` |
| `encode_format_gray_one`, `_gray_eight`, `_gray_sixteen`, `_float_gray` | `IHDR,eXIf,pHYs,iDOT,IDAT,IDAT,IEND` | `IHDR,eXIf,pHYs,IDAT,IEND` |
| `encode_format_mask`, `_alpha_only` | `IHDR,iCCP,eXIf,pHYs,iDOT,IDAT,IDAT,IEND` | `IHDR,eXIf,pHYs,IDAT,IEND` |
| `encode_format_wide_sixteen` | `IHDR,iCCP,cICP,eXIf,pHYs,iDOT,IDAT,IDAT,IEND` | `IHDR,cICP,eXIf,pHYs,IDAT,IEND` |

- `jpeg_quality`, `jpeg_quality_negative_infinity`: the quantization tables and sampling are the
  oracle's (`Tests/JPEGTablesApp`), but at quality 0 three decoded components differ by up to 16/255
  (blue of the fourth quadrant: oracle 0.478431, target 0.541176). `jpeg_quality` also records the
  length: 933, 1067 and 1328 bytes at 0, 0.5 and 1, where the target writes 844, 962 and 1237. No
  rule found explains either. The recorded frame header and densities agree; the other segments and
  the coded data are not recorded.

### `UIImage.pngData()` of a CMYK image traps

`encode_format_cmyk`: the oracle records an 8-bit RGB PNG with an `sRGB` chunk. The conversion is
through Apple's CMYK profile, which the target does not have (`ImageIO/ImageDestination`'s gap too).
`jpegData` of a device or generic CMYK image writes a four-component JPEG without a profile; the
probe traps before it reaches that call, and nothing decodes the oracle's file.

### What the goldens do not record of the encoded data

No probe is added or changed by the encoding item (its goal), so these stay open, not verified
against the oracle.

- PNG chunk bodies: the `encode_format_*` goldens record the first 29 bytes (signature and `IHDR`)
  and the chunk names. They record no chunk length and no bytes of `iDOT`, `iCCP` or `eXIf`, for
  any input (gray, mask, alpha only, wide 16 bits, RGBA) or a second size. `png_scale_density`
  records the `pHYs` values of an RGBA image of 40×24 at scales 1 and 2 only.
- The JPEG file of `jpeg_quality`'s image at qualities 0, 0.5 and 1: each marker segment with its
  length and bytes, and the bytes of the scan.
- Encoded sample values: the `encode_format_*` goldens decode nothing. Unrecorded are the samples
  of a mask and of an alpha-only image at several values; of a float gray image holding values
  below 0, 0.25, 0.5, above 1 and NaN (the probe's bytes are all 64); and of CMYK images over
  several component values.
- PNG depth and color type: no golden records the `IHDR` for 2- or 4-bit gray, an indexed image,
  gray with alpha as input, 1-bit gray with a decode array, or a `masking(_:)` image.

### Files, thumbnails and right-to-left copies

What the goldens record of `init(contentsOfFile:)`, the thumbnail methods and the completions is in
"Target implementation slice" of the memo, with the target's choices for the rest; the inputs that
would settle them are in "Not probed". Two parts have no probe, because the item's goal does not name
them:

- `preparingForDisplay()`: object and `cgImage` identity, `renderingMode`, `capInsets`, format and
  samples for PNG and JPEG images, and the answer for `UIImage()`. Open, not verified against the
  oracle.
- `imageFlippedForRightToLeftLayoutDirection()`: identity, the flag and its copies, equality,
  `cgImage`, orientation and drawing. Open, not verified against the oracle.

Open, not verified against the oracle, since the item's probes are all used:

- Files: the order in which variants are searched when the screen's scale is not among them, and
  suffixes other than `@2x` and `@3x` as variants of a plain name.
- Thumbnails: a negative height, sides whose ratio leaves less than one pixel, sources that are
  opaque, translucent, gray, tinted or mirrored, and what becomes of cap and alignment insets.

Besides those:

- `pngData()` also traps for a masked image (`masking(_:)`), and both encoders for a float image
  other than 32-bit gray without alpha or half-float extended sRGB, and for one wider or taller
  than 65500 pixels. `jpegData` traps for a half-float image and for CMYK with alpha.
- A thumbnail of a wide-color image is made in sRGB, and one of more than 16384 pixels on an axis,
  or of an animated image, traps.
- The target has no right-to-left layout: `UIImageView` does not mirror a flagged image.

### Drawing without a golden

These trap or are undefined by the goldens; none has a public probe.

- `draw(at:)`, `draw(in:)` and `drawAsPattern(in:)` of an animated image trap.
- `drawAsPattern(in:)` of a template image without a tint traps.
- A part of a resizable image reduced to less than two destination pixels, in an image that may be
  interpolated, traps in `CGContext.draw(_:in:byTiling:)`.

- Open, not established by the goldens: how a resizable image is cut where image and context
  scale differ, when `down` or mirrored, how it tiles when turned, how its stretched parts are
  filtered, and where the destination is smaller than its caps. The memo's "Not probed" names the
  inputs.
- Review finding open, not verified against the oracle: `Sources/UIKit/UIImage.swift`:186: Open, not verified against the oracle: UIImage(data:) and UIImage(data:scale:) with GIF or WebP data, still or animated: size, images, duration, the pixels of cgImage, and imageOrientation for a WebP with an Exif orientation. The target returns the first composed frame as a still image with orientation up.
- Review finding open, not verified against the oracle: `Sources/CoreGraphics/ImageDrawing.swift`:644: UIImage.draw(in:) of a resizable image with a part drawn smaller than its source in a context whose interpolationQuality is .none: which source pixels are sampled.
- Review finding open, not verified against the oracle: `Sources/UIKit/UIImage+Drawing.swift`:11: UIImage.drawAsPattern(in:) of an image made with resizableImage(withCapInsets:resizingMode:): whether caps and resizing mode affect the pattern.
- Review finding open, not verified against the oracle: `Sources/UIKit/UIImage.swift`:80: flipsForRightToLeftLayoutDirection of UIImage.animatedImage(with:duration:) when the first frame is a right-to-left flipping copy.
- Review finding open, not verified against the oracle: `Sources/UIKit/UIImage+Named.swift`:82: `UIImage(named:in:compatibleWith:)` with traits that set a `displayScale` other than the screen's: the target ignores the scale and takes the largest present; the simulator's choice is not observed.

## System icons without one in the set

`Sources/UIKit/SystemIcons/SystemIconTable.swift` maps Apple's symbol names to icons of Material
Symbols (`ThirdParty/material-symbols`, ADR-0302). The names below are literals of the apps of
`apps/` for which the simulator gave an image (`UIKit/SymbolNames`) and which have no fitting icon
in the set, so the table lacks them. The target gives an image for such a name too; its size and its
drawing trap with the name. Every literal of `docs/spec/UIKit/symbol-name-literals.tsv` that the
simulator gave an image for is in the table or in this list.

The first count is of the literals written as a `systemName:` or `systemImage:` argument, alone, in a
ternary or after `??`, outside comments (0 for the names first found by `UIKit/SymbolNames`, by the
earlier claim that all such arguments were listed or mapped). The second is of all literals without
interpolation that equal the name, as `symbol-name-literals.tsv` counts them; a few older rows hold
the earlier count. A literal that is also the name of an image or symbol set of an app's own is
counted like any other. Names built at run time are not counted.

The names that the simulator gave nil for give nil on the target (ADR-0332), `nsfw` among them.
The table also holds `wallet.fill` and `code.on.square`, for which the simulator gave nil; the
recorded answer wins, so their icons are not shown.

| Name | As `systemName:` or `systemImage:` | All literals |
|---|---:|---:|
| `a` | 0 | 290 |
| `atom` | 0 | 24 |
| `swift` | 0 | 18 |
| `k` | 0 | 8 |
| `left` | 0 | 5 |
| `level` | 0 | 5 |
| `centsign.circle` | 0 | 4 |
| `right` | 0 | 4 |
| `app.connected.to.app.below.fill` | 0 | 3 |
| `pencil.tip.crop.circle` | 1 | 3 |
| `square.and.arrow.up.badge.clock` | 0 | 3 |
| `2h` | 0 | 2 |
| `a.circle` | 0 | 2 |
| `centsign.circle.fill` | 0 | 2 |
| `m.circle` | 0 | 2 |
| `platter.filled.bottom.iphone` | 1 | 2 |
| `selection.pin.in.out` | 1 | 2 |
| `star.slash.fill` | 1 | 2 |
| `tortoise` | 0 | 2 |
| `ac` | 0 | 1 |
| `alternatingcurrent` | 1 | 1 |
| `arrow.up.and.down.and.sparkles` | 0 | 1 |
| `arrow.up.heart` | 0 | 1 |
| `arrowtriangle.right.and.line.vertical.and.arrowtriangle.left.fill` | 1 | 1 |
| `arrowtriangle.up.circle` | 0 | 1 |
| `binoculars` | 0 | 1 |
| `burn` | 0 | 1 |
| `circle.dashed.inset.fill` | 0 | 1 |
| `circle.dotted.and.circle` | 0 | 1 |
| `coloncurrencysign.square.fill` | 1 | 1 |
| `d.square.fill` | 0 | 1 |
| `divide` | 0 | 1 |
| `document.on.trash` | 0 | 1 |
| `drop.triangle.fill` | 1 | 1 |
| `eye.trianglebadge.exclamationmark` | 0 | 1 |
| `f.circle` | 0 | 1 |
| `f.square` | 0 | 1 |
| `firewall` | 0 | 1 |
| `fish` | 0 | 1 |
| `fleuron` | 0 | 1 |
| `fossil.shell.fill` | 0 | 1 |
| `guitars` | 0 | 1 |
| `h.square.fill` | 1 | 1 |
| `heart.circle.fill` | 1 | 1 |
| `laptopcomputer.trianglebadge.exclamationmark` | 1 | 1 |
| `lock.app.dashed` | 0 | 1 |
| `m.square.fill` | 0 | 1 |
| `moon.circle.fill` | 1 | 1 |
| `newspaper.circle.fill` | 1 | 1 |
| `number.circle` | 1 | 1 |
| `person.2.crop.square.stack.fill` | 1 | 1 |
| `person.crop.circle.badge.moon` | 1 | 1 |
| `person.fill.questionmark` | 0 | 1 |
| `person.icloud` | 0 | 1 |
| `photo.badge.checkmark` | 0 | 1 |
| `photo.circle.fill` | 1 | 1 |
| `pi` | 0 | 1 |
| `popcorn` | 0 | 1 |
| `rays` | 1 | 1 |
| `rectangle.portrait.center.inset.filled` | 0 | 1 |
| `shareplay` | 1 | 1 |
| `siri` | 0 | 1 |
| `square.and.arrow.up.trianglebadge.exclamationmark` | 0 | 1 |
| `star.slash` | 0 | 1 |
| `sun.max.circle` | 1 | 1 |
| `sun.max.circle.fill` | 1 | 1 |
| `text.badge.star` | 1 | 1 |
| `text.page.slash` | 0 | 1 |
| `w.square.fill` | 0 | 1 |
| `xmark.seal` | 0 | 1 |
| `xmark.seal.fill` | 1 | 1 |

- Review finding open, not verified against the oracle: `Sources/UIKit/UIImage.swift`:13: Equality and hashing of `UIImage.Configuration`, for example of two reads of `UITraitCollection.imageConfiguration` from one collection, are unverified.
- Review finding open, not verified against the oracle: `Sources/UIKit/UIImage.swift`:281: What an image view shows, and its intrinsic size, after an appearance is unregistered from the asset of the image it shows and its interface style then changes.
- Review finding open, not verified against the oracle: `Sources/UIKit/UIImage.swift`:268: Whether copies (rendering mode, tint, configuration, resizable) of an image registered in a UIImageAsset keep that asset and follow the appearance; the target gives each copy an asset of its own.
- Review finding open, not verified against the oracle: `Sources/UIKit/UIImage+Drawing.swift`:37: Which bitmap drawing an image (draw(at:), draw(in:)) uses when its UIImageAsset holds light and dark images, under each current trait collection; the target draws the variant of the current appearance.
- Review finding open, not verified against the oracle: `Sources/UIKit/UIImage.swift`:291: What an image view and drawing show for an image whose registration in a UIImageAsset was replaced by a later image for the same appearance, and what its imageAsset answers.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/AssetImages.swift`:114: Which bitmap and what size SwiftUI's Image(uiImage:) shows in light and dark for an image whose UIImageAsset holds both appearances with different sizes; the target draws the color scheme's variant in the assigned image's size.
