<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/CGImage

Spec memo for `CGImage` and `CGDataProvider` as values (PROMPT.md §7.6 step 2, subsequently implemented on the target). Documentation summaries are in our own words. The oracle answers below
cite the committed public goldens in `conformance/goldens/CoreGraphics/CGImage/`.

## Sources

Fetched 2026-12-18 from developer.apple.com (the JSON form of each reference page), one page at a
time. `CG` is https://developer.apple.com/documentation/coregraphics, `I` is CG/cgimage, `D` is
CG/cgdataprovider, `Q` is
https://developer.apple.com/library/archive/documentation/GraphicsImaging/Conceptual/drawingwithquartz2d
(the archived Quartz 2D Programming Guide).

| Tag | Page |
|---|---|
| [I] | I |
| [new] | I/init(width:height:bitspercomponent:bitsperpixel:bytesperrow:space:bitmapinfo:provider:decode:shouldinterpolate:intent:) |
| [mask] | I/init(maskwidth:height:bitspercomponent:bitsperpixel:bytesperrow:provider:decode:shouldinterpolate:) |
| [get] | I/width, height, bitspercomponent, bitsperpixel, bytesperrow, colorspace, dataprovider, ismask, shouldinterpolate |
| [alpha] | I/alphainfo |
| [info] | I/bitmapinfo |
| [decode] | I/decode |
| [intent] | I/renderingintent |
| [late] | I/uttype, byteorderinfo, pixelformatinfo |
| [copy] | I/copy() |
| [copyCS] | I/copy(colorspace:) |
| [crop] | I/cropping(to:) |
| [make] | CG/cgcontext/makeimage() |
| [D] | D |
| [Dinit] | D/init(data:), init(datainfo:data:size:releasedata:), init(filename:), init(url:) |
| [Dcb] | D/init(sequentialinfo:callbacks:), init(directinfo:size:callbacks:) |
| [Dget] | D/data, info |
| [seq] | CG/cgdataprovidersequentialcallbacks and its member pages |
| [dir] | CG/cgdataproviderdirectcallbacks and its member pages |
| [fn] | CG/cgdataprovider...callback, the eight pages of the callback types |
| [ai] | CG/cgimagealphainfo and the pages of `none`, `first`, `noneSkipFirst`, `alphaOnly` |
| [bi] | CG/cgbitmapinfo and the pages of its constants |
| [bo] | CG/cgimagebyteorderinfo and its member pages |
| [pf] | CG/cgimagepixelformatinfo and its member pages |
| [host] | CG/kcgbitmapbyteorder16host, CG/kcgbitmapbyteorder32host |
| [CFDa] | https://developer.apple.com/documentation/corefoundation/cfdata |
| [CFU] | https://developer.apple.com/documentation/corefoundation/cfurl |
| [Qctx] | Q/dq_context/dq_context.html |
| [Qimg] | Q/dq_images/dq_images.html |
| [Qdata] | Q/dq_data_mgr/dq_data_mgr.html |

## Scope

The 131 entries below, of those in `api-docs/CoreGraphics.json` with `"area": "CoreGraphics/CGImage"`.
The area also holds the entries of `CGImageAlphaInfo` and `CGBitmapInfo` that `CoreGraphics/BitmapContext`
probes, and those that complete its types, which [CGImageInventory.md](CGImageInventory.md) describes.

- `CGImage`: its two initializers from raw data, the properties, `copy()`, `copy(colorSpace:)`,
  `cropping(to:)`; and `CGContext.makeImage()`.
- `CGDataProvider`: its six initializers, `data`, `info`, the two callback structures and the
  eight callback types.
- `CGImageByteOrderInfo` and `CGImagePixelFormatInfo`; the four cases of `CGImageAlphaInfo` and the
  constants of `CGBitmapInfo` that `CoreGraphics/BitmapContext` did not list; the two host-order
  constants. With them `CGImageAlphaInfo` is transcribed whole.
- `CFData` and `CFURL`, as names with their conformances. They are C types bridged to `NSData`
  [CFDa] and `NSURL` [CFU]: app code writes `data as CFData` and `provider.data as Data?` with
  Foundation imported. `CoreGraphics/CGColor` did the same for `CFString`.

How the entries were transcribed: a platform without a version on the page is left out of
`availability`; `==`, `hash(into:)`, `hashValue` and `rawValue` have no member page here and carry
`requirementOf` with the protocol's page; a declaration from iOS 27.3 deprecated on its page keeps
`deprecatedAt`, and is not deprecated for the oracle's SDK. Protocol requirements can share the
conformance's compile probe, as `allCases` does for the two CaseIterable enumerations.
`Copyable`, `Escapable` and `SendableMetatype` have no entries.

Not specified here: masking (`masking(_:)`, `copy(maskingColorComponents:)`) and what they do when
drawn (`CoreGraphics/ClipMasks`), drawing, that of an image mask by itself included
(`CoreGraphics/ImageDrawing`), and what
`docs/known-gaps/CoreGraphics/CGImage.md` lists.

## Documented behavior

Creation from a provider [new] [Qimg]
- The provider gives raw samples in the layout the other arguments describe; it is not encoded data.
- `width` and `height` count pixels, `bytesPerRow` is the stride. `bitsPerPixel` is at least
  `bitsPerComponent` times the components of a pixel.
- `bitmapInfo` says whether and where alpha is stored, and whether components are integers or floats.
- `decode` is nil, or holds one pair of limits per component; values are mapped linearly into that
  range when the image is rendered. The count is stated two ways on one page: the general sentence
  includes alpha, the RGB example has six numbers, so none for alpha. [Qimg] has six too.
- `shouldInterpolate` and `intent` are settings for drawing.
- The result is optional; no page says for which arguments it is nil.

Image masks [mask]
- A mask has no color space; its samples have 1, 2, 4 or 8 bits. Larger samples let less of the fill
  color through. `isMask` tells a mask from an image [get]; `alphaInfo` of a mask is `none`
  [alpha] and `renderingIntent` is `defaultIntent` [intent].

Pixel layout [ai] [bi] [Qimg]
- `last` and `premultipliedLast` have alpha in the least significant bits of a pixel (RGBA), `first`
  and `premultipliedFirst` in the most significant (ARGB). The skip cases have unused bits there.
  `none` is the same as `noneSkipLast` [Qimg]. `alphaOnly` has no color.
- The byte order constants say how the 16-bit or 32-bit units of a pixel lie in memory.
- `floatComponents` is combined with an alpha case for float samples. `alphaInfoMask` selects the
  alpha part of a `CGBitmapInfo` [info].
- [Qimg] draws layouts with 16 bits per pixel and 5 per component, and 32 bits per pixel with 8 per
  component, and mentions 128 bits per pixel of floats. [Qctx] has a table of formats for contexts;
  it gives none for images.

Properties
- They return the parameters of the image [get]. `bitsPerComponent` is said to be 1, 2, 4 or 8, which
  leaves out the 5, 16 and 32 that other pages use (U4).
- `decode` is nil where remapping is not allowed [decode].
- `utType` names the image's type identifier [late]. `byteOrderInfo` and `pixelFormatInfo` have
  declarations only [late].

Copies
- `copy()` gives a copy [copy].
- `copy(colorSpace:)` replaces the space and keeps the rest. It is nil for a mask, and when the
  number of components of the two spaces differs [copyCS]. The page calls the space replaced, not
  the samples converted; U17 checks it.

Cropping [crop]
- The rectangle is enlarged to whole numbers as `CGRect.integral` does, intersected with the image's
  bounds, and the pixels inside become the new image. (0, 0) is the first pixel of the data and y
  grows with the rows in memory. A rectangle outside the image gives nil.
- The result keeps a reference to the original image.

Snapshot of a context [make]
- `makeImage()` copies the bitmap (possibly only when the context is next changed); later drawing
  does not change the image. The result is nil when the image cannot be made.

Data providers [D] [Dinit] [Dcb] [Dget] [Qdata]
- A provider stands for a source of bytes. `init(data:)` reads a `CFData`.
  `init(dataInfo:data:size:releaseData:)` reads the caller's memory, and calls `releaseData` with the
  info pointer, the data pointer and the size when the memory is no longer needed [fn].
- `init(filename:)` and `init(url:)` are nil when the file cannot be opened or the data not reached.
- A sequential provider has functions that copy the next bytes, skip forward, return to the
  beginning, and release the info pointer [seq]. A direct one has functions that give a pointer to all
  bytes, release that pointer, copy bytes from a position, and release the info pointer; at least one
  of the pointer and position functions is needed, and the pointer is used when both are there
  [dir]. `version` is 0 in both. The copying functions return the number of bytes copied, 0 at the end [fn].
- `data` is a copy of the provider's bytes [Dget]. `info` has a declaration only.

## How the probes are to record

- Every image is made from bytes the probe states: no file of Apple's, no encoded image.
- Bytes read back are recorded as integers in order, whole for images of a few pixels. They are exact
  values, not samples with a tolerance. The count is recorded beside them.
- Source bytes are all different, so that a changed order, stride or offset shows. Row padding has
  values of its own, different from every sample.
- Widths and heights differ. Images are at most 8 pixels on a side unless the stride is the subject.
- Memory given to `init(dataInfo:...)` stays allocated until the release function is called or the
  probe ends. Callback functions are C functions and cannot capture: counts and arguments go
  through the info pointer.
- Optional results are recorded as nil or not before their properties are read.

### Pixel formats

"Each recorded pixel format" means the rows below. For each: whether the initializer gives an image,
all properties, and the bytes read back, with a stride longer than the row needs. Sizes are 3 by 2,
except the 1, 2 and 4 bit rows (9 by 2, which ends inside a byte). RGB is the device RGB space, gray
the device gray space; F19 repeats F3 in sRGB and F20 repeats F1 in generic gray gamma 2.2.

| Row | Space | Bits per pixel | Bits per component | Alpha and flags |
|---|---|---|---|---|
| F1 | gray | 8 | 8 | `none` |
| F2 | RGB | 24 | 8 | `none` |
| F3 | RGB | 32 | 8 | `premultipliedLast` |
| F4 | RGB | 32 | 8 | `premultipliedFirst` |
| F5 | RGB | 32 | 8 | `last` |
| F6 | RGB | 32 | 8 | `first` |
| F7 | RGB | 32 | 8 | `noneSkipLast` |
| F8 | RGB | 32 | 8 | `noneSkipFirst` |
| F9 | RGB | 32 | 8 | `premultipliedFirst` with `byteOrder32Little` (BGRA in memory) |
| F10 | RGB | 32 | 8 | `premultipliedLast` with `byteOrder32Big` |
| F11 | RGB | 16 | 5 | `noneSkipFirst` with `byteOrder16Little` |
| F12 | RGB | 64 | 16 | `premultipliedLast` with `byteOrder16Little` |
| F13 | RGB | 128 | 32 | `premultipliedLast` with `floatComponents` and `byteOrder32Little` |
| F14 | RGB | 64 | 16 | `premultipliedLast` with `floatComponents` and `byteOrder16Little` |
| F15 | gray | 16 | 8 | `premultipliedLast`, and `last` |
| F16 | gray | 8 | 8 | `alphaOnly` |
| F17 | gray | 1, 2, 4 | 1, 2, 4 | `none` |
| F18 | gray | 16 | 16 | `none` with `byteOrder16Little` |
| F19 | sRGB | 32 | 8 | `premultipliedLast` |
| F20 | gamma 2.2 gray | 8 | 8 | `none` |
| F21 | RGB | 16 | 5 | `noneSkipFirst`, `byteOrder16Little` and pixel format `RGB555` |
| F22 | RGB | 16 | 5, and 6 | `none`, `byteOrder16Little` and pixel format `RGB565` |
| F23 | RGB | 32 | 10 | `noneSkipLast` and `noneSkipFirst`, `byteOrder32Little` and pixel format `RGB101010` |
| F24 | RGB | 32 | 10 | as F23 with `RGBCIF10` |

F21 to F24 put the case's raw value into `CGBitmapInfo(rawValue:)` by a bitwise or.

## Questions investigated

Types and constants
- U1. The raw value of every case of `CGImageAlphaInfo`, `CGImageByteOrderInfo` and
  `CGImagePixelFormatInfo`, of every constant of `CGBitmapInfo` and of the two host constants. No rule
  generates them: record the domain whole. (`CoreGraphics/BitmapContext/enum_values` has
  `premultipliedLast`, `premultipliedFirst`, `noneSkipLast`, `last` and `byteOrder32Big`.)
- U2. `allCases` of the three enumerations: which cases, in which order, the mask cases included or
  not. The text of `debugDescription` of every case of the three and of the `CGBitmapInfo`
  constants: the domain is recorded whole. `init(rawValue:)` with a number no case has: nil, or a
  value that returns the number.
- U3. The text of `String(reflecting:)` for the types `CGImage`, `CGDataProvider`, `CFData`, `CFURL`,
  the two callback structures and the two new enumerations: under `CoreGraphics` or `__C`, with or
  without `Ref`.

Creation of images
- U4. For each row F1 to F24: nil or an image, and whether `bitsPerComponent`, `bitsPerPixel`,
  `bytesPerRow`, `alphaInfo`, `bitmapInfo`, `byteOrderInfo`, `pixelFormatInfo` and `colorSpace` return
  exactly what was passed, or a normalized form.
- U5. Nil or an image, one argument wrong at a time, from a valid 3 by 2 RGBA image: width 0, height 0,
  width -1, height -1; a stride one byte short of the row, a stride of 0, an odd stride long enough;
  8 bits per component with 24 bits per pixel and `premultipliedLast`; 32 bits per pixel with 5 bits
  per component; 0 bits per component; `alphaOnly` in RGB; a gray space with the RGBA layout;
  `CGBitmapInfo(rawValue:)` with alpha part 31.
- U6. A provider with fewer bytes than `bytesPerRow * height` (short by one row, by one byte, only
  without the padding of the last row, and empty), and one with more: nil or an image, and then the
  bytes and count that `dataProvider` gives: those of the source, or cut or filled to the size.
- U7. `decode`: whether the property is nil after nil; after an array, whether it gives the same
  numbers in the same order; after the identity array (0, 1 for each component) nil or the array;
  whether the image keeps its own copy (change the array's memory after creation). Read 6 numbers
  for RGB and 2 for gray and for a mask, never past the array that was passed.
- U8. `shouldInterpolate` and `renderingIntent` return what was passed: both Booleans, all five
  intents.
- U9. `utType` of an image made from raw bytes, of one from `makeImage()`, and of a copy and a crop: nil or a string.

Masks
- U10. A mask of 1, 2, 4 and 8 bits per component: `isMask`, `colorSpace` (nil or not), `alphaInfo`,
  `bitmapInfo`, `decode` and the bytes. A mask of 16 bits, of 3 bits, and one whose bits per pixel
  exceed its bits per component: nil or a mask.

Identity and equality
- U11. `==` and `hashValue` agreement of: an image and itself, two images made from equal arguments and
  one provider, an image and its `copy()`, its `copy(colorSpace:)` with the same space, and its crop to
  its whole bounds; and `===` for the last three. The answers tell equality by object from equality by content.
- U12. The same for providers: two made from one `CFData`, and the `dataProvider` of an image compared
  with the one passed in and with a second read of the property (`===` and `==`).

Bytes
- U13. `dataProvider?.data` of an image with padded rows: the source bytes, padding included, or the
  packed rows. For a non-native byte order (F9, F11, F12): the order in memory, unchanged or not.
- U14. Changing the source after the image is made: the caller's memory under
  `init(dataInfo:...)`, and an `NSMutableData` passed as `CFData`. Whether `data`, read for the first
  time after the change and again after an earlier read, gives the old or the new bytes.

Copies and crops
- U15. `copy()`: equal properties and bytes, for an image and for a mask.
- U16. Properties and bytes of a crop of a 5 by 4 image to (1, 1, 3, 2): the crop's `bytesPerRow`
  (of the source, or of the new width), and whether the bytes start at the crop's first pixel, at its first
  row, or are all those of the source, with their count. The same for a crop of a crop, a crop of a
  1-bit image starting inside a byte, and a crop of a mask. For sub-byte samples, distinguish
  the returned row count from the requested height, and check whether byte-aligned origins
  and the left edge keep the source stride. The initial `crop_bit_*`, `crop_mask_*` and
  `crop_four_bit_*` cases use a 13-by-5 source with stride 8 and distinct bytes in each row.
  For each layout they compare a one-row and a three-row crop starting inside a byte,
  a three-row byte-aligned crop, a three-row crop at x 0, and crops starting at y 1
  with both unaligned and aligned x origins. The recorded size, layout, byte count and
  bytes distinguish truncation to one row, omission of the last row, and full row readback,
  as well as the source versus packed stride and the row from which the bytes come.
  The `*_tall` cases extend the sources to 24 rows with the same initial bytes. Each
  `*_tall_wide_stride`, `*_tall_wide_crop`, `*_tall_other_origin` and `*_tall_two_rows`
  changes just one argument from that case: stride 10 instead of 8, crop width 7 instead
  of 5, a different unaligned x, or crop height 2 instead of 3. For 4-bit samples there
  is only one unaligned bit offset, so the other x moves one byte farther into the row.
  The source has at most 240 bytes, with distinct byte values; the `*_tall_distinct_pattern`
  cases change only the byte sequence to distinguish candidate source positions that
  yield the same shifted bits in the original sequence.
  The `crop_bit_perturb_*`, `crop_mask_perturb_*` and `crop_four_bit_perturb_*` cases
  map source-byte contributions directly. For each depth, the 5-by-3 unaligned crop
  uses a 13-pixel-wide source with (height, stride) pairs (5,8), (9,8), (24,8),
  (5,10) and (24,10). Each case first reads an all-zero source (offset -1), then
  sets exactly one byte to 255 at each possible offset. The parallel arrays record
  the source offset, packed stride, data length and full data bytes for every input.
  A stride or data count of -1 records a missing image or missing data respectively.
  Each case creates at most 241 images and drains the autorelease pool between inputs.
  The `*_perturb_24_8_w5_h4` and `*_perturb_24_8_w5_h5` cases extend the same
  unaligned crops to four and five rows at every depth. In the 4-bit layout,
  the `crop_four_bit_perturb_24_*_w*_h3` cases compare strides 7, 9 and 10 at
  widths 5 and 7, together with the existing `crop_four_bit_perturb_24_10`
  (width 5). Packed stride times crop height is 9 for width 5 and 12 for width
  7 if the observed packed strides persist. These inputs test equality with
  the source stride as well as both sides of that boundary.
  The `crop_mask_perturb_24_*_w5_h6` and `crop_four_bit_perturb_24_*_w5_h6`
  cases use six-row crops at width 5 with the same unaligned x of 1. Each depth
  compares source strides 8, 9 and 10 at source height 24, recording the output
  of every single-byte perturbation as above.
  Four further four-bit cases compare width 5, source stride 9, crop heights
  7 and 8, and width 7, source stride 8, crop heights 5 and 6. All use a
  13-by-24 source and crop origin (1, 0), with the same exhaustive byte
  perturbations. The packed stride, data count and full output for each
  perturbation distinguish source position changes from a partial output row.
- U17. `copy(colorSpace:)` from device RGB to sRGB and from device gray to gamma 2.2 gray: bytes
  unchanged or converted, and the space returned. To a space with another number of components and on a
  mask: nil, as documented. On an `alphaOnly` image: nil or not.
  The first oracle run recorded no source image in `format_alpha_gray` or `copy_alpha`.
  The latter now records source existence explicitly. `copy_alpha_snapshot` attempts the same
  question with a bitmap context and records its existence and the snapshot's alpha mode.
  The second oracle run confirms that the context exists and creates a snapshot, but the
  snapshot reports alphaInfo.none (raw value 0). The nil copy of that snapshot observes a
  different alpha mode. This part of U17 cannot be reached by the recorded constructors.
- U18. Crop rectangles: fractional (0.5, 0.5, 1, 1 gives 2 by 2 if rounded outward); partly outside on
  each side; touching the image from outside; wholly outside; zero width; zero size inside a pixel
  (0.5, 0.5, 0, 0); negative width and height inside the image; `.null`; `.infinite`; `.zero`; an
  origin of NaN. For each: nil or the size, and the first pixel's bytes.

Snapshots
- U19. `makeImage()` for contexts of `premultipliedLast`, `premultipliedFirst` with
  `byteOrder32Little`, `noneSkipLast`, and gray `none`, with a stride of the probe's own and with an automatic one:
  all properties (`bytesPerRow` like the context's or packed; `shouldInterpolate`, `renderingIntent`,
  `decode`), and the bytes, padding included, with their count.
- U20. The snapshot is unchanged after a fill; after a write through `data`; and after a write to
  caller memory given to the context, each read before the change and not read before it. [make] promises it
  for drawing only.
- U21. Two snapshots of an unchanged context: equal or not. The snapshot's bytes after the context is gone.

Data providers
- U22. `data` of a provider from empty `Data`, and from `init(dataInfo:...)` with size 0: a provider or
  nil, data of length 0 or nil. Two reads of `data`: equal bytes.
  For Foundation `Data` sliced at a nonzero index, `provider_data_slice` records the
  input start index and the returned data's start index, count and bytes. This distinguishes
  preserving the slice's indices from returning data indexed from zero. `crop_provider_data_slice`
  uses the same slice as a 3-by-3 RGBA image and records the bytes of a 2-by-2 crop at (1, 1),
  distinguishing offsets relative to the slice from offsets relative to the original buffer.
- U23. `releaseData`: how often it is called, with which arguments, and when: after the last
  reference to the provider goes, with an image still holding the provider, and after that
  image goes. Whether reading `data` before it changes that, and whether a `Data` read earlier stays valid.
- U24. `info` of providers from each initializer, with a nil and a non-nil info pointer: the pointer
  passed, or nil, or another. Record whether it equals the passed pointer, never the address.
- U25. A direct provider: the sequence of calls (names, positions and counts) for one and two reads
  of `data`, with the pointer function only, the position function only, and both. What `data` gives when the
  position function returns fewer bytes than asked, and when the pointer function returns nil. Nil
  or a provider for callbacks with neither function, for `version` 1 and for a negative size.
- U26. A sequential provider: the sequence of calls for one and two reads of `data`, whether the second
  read rewinds, and the bytes. The source ends after at most 64 bytes. Nil or a provider for callbacks without `getBytes`.
- U27. An image on a direct and on a sequential provider: whether creation calls any function, and the bytes read back.
- U28. `releaseInfo` is called once, after the provider and its images are gone. With a nil result of
  the initializer: called or not.
- U29. `init(filename:)` and `init(url:)` on a file the probe writes to its own temporary folder: the
  bytes; on an absent path, and on a folder: nil or a provider. After the file is rewritten or removed
  between creation and the first read of `data`: the old or the new bytes, or nil.
- U30. The values of `init()` of the two callback structures: `version` 0 and all functions nil.

Core Foundation names
- U31. `Data as CFData`, `CFData as Data`, `NSData as CFData`, `URL as CFURL` and `CFURL as URL` compile
  with Foundation imported; a round trip keeps the bytes and the string; two `CFData` with equal
  bytes are equal and hash alike.

A call that ends the process is recorded only as such, with its precondition and the neighboring inputs that return.

## Oracle answers

Names below refer to `.json` goldens in this area's public golden directory. Each of the 129
`compile_*` goldens records `compiles: true`, including the recorded Sendable, CaseIterable and
CustomDebugStringConvertible requirements. The observations are for the tested arguments.

Types and constants

- U1–U2. `values_CGImageAlphaInfo` records raw values 0 through 7, in the order none,
  premultipliedLast, premultipliedFirst, last, first, noneSkipLast, noneSkipFirst, alphaOnly.
  `allCases` has that order and debug text is the corresponding case name.
  `values_CGImageByteOrderInfo` records mask 28672, orderDefault 0, order16Little 4096,
  order32Little 8192, order16Big 12288 and order32Big 16384.
  `values_CGImagePixelFormatInfo` records mask 983040, packed 0, RGB555 65536, RGB565 131072,
  RGB101010 196608 and RGBCIF10 262144. The latter two enumerations exclude the mask from
  `allCases`, in the listed order, and print its debug text as `init(rawValue: 28672)` and
  `init(rawValue: 983040)` respectively. Other debug texts are the case names. All three
  raw-value initializers return a value with raw value 123456 for that unknown input.
  `bitmap_constants` records alphaInfoMask 31, floatInfoMask 3840, byteOrderMask 28672,
  floatComponents 256, byteOrderDefault 0, byteOrder16Little 4096, byteOrder32Little 8192,
  byteOrder16Big 12288, byteOrder32Big 16384, host16 4096 and host32 8192. Its whole debug
  text domain uses `CGBitmapInfo(alpha: .none, component: .integer, byteOrder: .orderDefault, pixelFormat: .packed)`
  for default, changing the named field for each flag. The masks use `.init(rawValue: 31)`,
  `.init(rawValue: 3840)` and `.init(rawValue: 28672)` in the alpha, component and byteOrder
  fields respectively. The float flag uses `.float`, and the host constants print their
  corresponding little-endian cases.
- U3. The eight `reflected_*` goldens record `__C.` as the prefix. CGImage, CGDataProvider,
  CFData and CFURL have a `Ref` suffix. The two callback structures and the two enumerations
  have their Swift spelling without the suffix.

Creation and readback

- U4 and U13. The table below gives the returned layout (component bits, pixel bits, stride),
  alpha, bitmap flags and pixel format as raw values. The probe name is also the golden citation.
  All non-nil rows retain the source dimensions, color space, byte order and every source byte
  in order, including padding. In particular BGRA and the 16-bit little-endian rows do not reorder
  bytes. Each count is twice the recorded stride. The 5-, 16- and 32-bit component rows contradict
  the restricted list in [get]. RGB555 gains a pixel-format flag even when none was passed.

  | Row | Golden | Layout | Alpha | Bitmap | Pixel format |
  |---|---|---|---:|---:|---:|
  | F1 | `format_gray8` | 8,8,7 | 0 | 0 | 0 |
  | F2 | `format_rgb24` | 8,24,13 | 0 | 0 | 0 |
  | F3 | `format_rgba` | 8,32,16 | 1 | 1 | 0 |
  | F4 | `format_argb` | 8,32,16 | 2 | 2 | 0 |
  | F5 | `format_straight_rgba` | 8,32,16 | 3 | 3 | 0 |
  | F6 | `format_straight_argb` | 8,32,16 | 4 | 4 | 0 |
  | F7 | `format_skip_last` | 8,32,16 | 5 | 5 | 0 |
  | F8 | `format_skip_first` | 8,32,16 | 6 | 6 | 0 |
  | F9 | `format_bgra` | 8,32,16 | 2 | 8194 | 0 |
  | F10 | `format_rgba_big` | 8,32,16 | 1 | 16385 | 0 |
  | F11 | `format_rgb555` | 5,16,10 | 6 | 69638 | 65536 |
  | F12 | `format_rgba16` | 16,64,28 | 1 | 4097 | 0 |
  | F13 | `format_rgba_float` | 32,128,52 | 1 | 8449 | 0 |
  | F14 | `format_rgba_half` | 16,64,28 | 1 | 4353 | 0 |
  | F15 | `format_gray_alpha` | 8,16,10 | 1 | 1 | 0 |
  | F15 | `format_gray_straight` | 8,16,10 | 3 | 3 | 0 |
  | F16 | `format_alpha_gray` | nil | | | |
  | F17 | `format_gray1` | 1,1,6 | 0 | 0 | 0 |
  | F17 | `format_gray2` | 2,2,7 | 0 | 0 | 0 |
  | F17 | `format_gray4` | 4,4,9 | 0 | 0 | 0 |
  | F18 | `format_gray16` | 16,16,10 | 0 | 4096 | 0 |
  | F19 | `format_srgb` | 8,32,16 | 1 | 1 | 0 |
  | F20 | `format_gamma_gray` | 8,8,7 | 0 | 0 | 0 |
  | F21 | `format_packed555` | 5,16,10 | 6 | 69638 | 65536 |
  | F22 | `format_packed565_five` | 5,16,10 | 0 | 135168 | 131072 |
  | F22 | `format_packed565_six` | nil | | | |
  | F23 | `format_rgb101010_noneSkipFirst` | 10,32,16 | 6 | 204806 | 196608 |
  | F23 | `format_rgb101010_noneSkipLast` | 10,32,16 | 5 | 204805 | 196608 |
  | F24 | `format_rgbcif10_noneSkipFirst` | nil | | | |
  | F24 | `format_rgbcif10_noneSkipLast` | nil | | | |

- U5. `create_zero_width`, `create_zero_height`, `create_negative_width`, `create_negative_height`,
  `create_short_stride`, `create_zero_stride`, `create_short_pixel`, `create_five_component`,
  `create_zero_component`, `create_alpha_rgb`, `create_wrong_space` and `create_invalid_alpha`
  all return nil. `create_odd_stride` accepts 13 bytes per row and returns all 26 bytes.
- U6. For a 3-by-2 RGBA image with stride 16, `create_short_row` and `create_below_last_row`
  return nil. `create_short_byte`, `create_last_padding` and `create_extra_bytes` succeed
  and return the original 31, 28 and 40 bytes respectively. This is consistent with requiring
  the last row's pixel bytes, without its padding. `create_bit_row_minimum` accepts eight bytes
  for a 9-by-2 1-bit image with stride six, and returns all eight; `create_bit_row_below_minimum`
  returns nil. `create_empty` has no provider, so does not reach image creation.
- U7. `decode_nil` returns nil. `decode_different` and `decode_identity` return the full six
  input values, unchanged after mutation of the input memory; the identity array is retained.
  `decode_gray` and `decode_mask` both return [0.8, 0.2].
- U8. `intent_defaultIntent` returns false and intent 0. The four `intent_absoluteColorimetric`,
  `intent_relativeColorimetric`, `intent_perceptual` and `intent_saturation` goldens return true
  and intents 1, 2, 3 and 4 respectively as passed.
- U9. `format_rgba`, `snapshot_rgba_16`, `copy_image` and `crop_inside` all record nil `utType`.
- U10. `mask_1_1`, `mask_2_2`, `mask_4_4` and `mask_8_8` preserve layout and bytes, with
  nil space and decode, mask true, alpha and bitmap flags 0, default intent. `mask_16_16` and
  `mask_3_3` return nil. `mask_4_8` succeeds but repacks the 9-by-2 image to 4 bits per pixel,
  stride 5, bytes [0,0,0,0,0,0,0,17,17,16]. Thus the properties need not return the original
  parameters as [get] suggests.
- U11. `image_equality` records equality, identity and hash agreement all as
  [true,false,false,true,true] for self, a second creation, copy(), same-space copy and
  whole-bounds crop. Equality follows object identity in these observations.
- U12. `provider_equality` records self equality, equality of two providers from one CFData,
  and equality of the image's provider to the original and a repeated read as [true,false,true,true].
  Identity agrees for the latter three comparisons, and the two distinct providers' hashes differ.
- U14. `provider_mutable_false` and `provider_mutable_true` return [99,2,3,4] after mutation,
  even after an earlier read of [1,2,3,4]. `provider_memory_8_false` and `provider_memory_8_true`
  similarly return [99,2,3,4,5,6,7,8]. `memory_image_false` and `memory_image_true` confirm
  the image sees its caller-memory provider's change to [91,2,3,4,5,6,7,8], including after
  prior readback. Thus these providers continue observing the source. The earlier byte array in
  `provider_memory_8_true` and the retained `Data` in `memory_image_true` keep the original bytes.

Copies and crops

- U15. `copy_image` and `copy_mask` preserve properties and the complete original bytes.
- U16. `crop_inside` keeps the source stride 24 and returns bytes 29 through 64 (36 bytes),
  starting at the first crop pixel and ending at the last, with intervening row bytes.
  `crop_nested` has the same stride and returns bytes 57 through 64. `crop_bit` repacks to
  layout [1,1,1] at size 5-by-2, returning only [4]; `crop_mask` repacks to [2,2,2] at
  size 5-by-2, returning only [4,8]. These two small sources yield just one packed row.
  The 18 goldens `crop_bit_*`, `crop_mask_*` and `crop_four_bit_*` with the suffixes
  below distinguish two cases for the 13-by-5 sources:

  - Byte-aligned x (including x 0): `*_aligned`, `*_left_edge` and `*_aligned_offset`
    keep the source stride 8. At a crop height of three they return 17, 18 and 19 bytes
    at depths 1, 2 and 4 respectively, the contiguous source bytes from the byte of
    the first crop pixel through the byte of the last crop pixel, including intervening
    row padding. This holds at y 1 as well as y 0.
  - Unaligned x: `*_one_row`, `*_three_rows` and `*_offset_row` repack to strides
    1, 2 and 3. A one-row crop returns the full packed row, which is shifted from
    the requested source row. For three-row crops there are more bytes than one
    packed row and fewer than stride times height. Bytes following the first packed
    row differ from those of the next source row. The recorded arrays are:

    | Suffix | 1-bit | 2-bit mask | 4-bit |
    | --- | --- | --- | --- |
    | `one_row` | [68] | [68,88] | [17,97,176] |
    | `three_rows` | [68,136] | [68,88,78,96] | [17,97,176,152,152] |
    | `offset_row` | [228,40] | [228,248,239,0] | [147,228,48,27,27] |

  The 18 tall-source goldens with the same three prefixes report the following
  packed strides and returned byte counts. Each entry is stride/count; the source
  is 13-by-24 in these cases.

  | Suffix | 1-bit | 2-bit mask | 4-bit |
  | --- | --- | --- | --- |
  | `tall` | 1/3 | 2/6 | 3/5 |
  | `tall_distinct_pattern` | 1/3 | 2/6 | 3/5 |
  | `tall_other_origin` | 1/3 | 2/6 | 3/5 |
  | `tall_two_rows` | 1/2 | 2/4 | 3/6 |
  | `tall_wide_crop` | 2/6 | 2/6 | 4/12 |
  | `tall_wide_stride` | 1/3 | 2/6 | 3/9 |

  Increasing source height alone extends the 1- and 2-bit results to full packed
  length ([68,136,64] and [68,88,78,96,223,240]); the 4-bit result remains five bytes
  [17,97,176,152,152]. Increasing source stride to 10 or reducing crop height to two
  gives full packed length at all three depths. Changing only the byte sequence in
  `*_tall_distinct_pattern` gives [0,68,204], [0,64,134,196,139,200] and
  [1,2,0,8,25], with the same lengths as `*_tall`.

  The 15 `crop_bit_perturb_*`, `crop_mask_perturb_*` and `crop_four_bit_perturb_*`
  goldens locate the source bytes contributing to each packed output row. For the
  three-row crops at y 0 with crop height times packed stride no greater than
  the source stride, the observed zero-based start offsets of packed rows 0, 1
  and 2 fit `0`, `4*S - 3*p` and `7*S - 5*p`, respectively, where `S` is the
  source stride and `p` the packed stride. The table gives the source offsets for
  rows 1 and 2 and the returned lengths for each probed source height. A dash
  denotes a height/stride combination without a probe.

  | Probe prefix | S | p | Row 1 | Row 2 | Height 5 count | Height 9 count | Height 24 count |
  | --- | --- | --- | --- | --- | --- | --- | --- |
  | `crop_bit_perturb` | 8 | 1 | 29 | 51 | 2 | 3 | 3 |
  | `crop_bit_perturb` | 10 | 1 | 37 | 65 | 2 | - | 3 |
  | `crop_mask_perturb` | 8 | 2 | 26 | 46 | 4 | 6 | 6 |
  | `crop_mask_perturb` | 10 | 2 | 34 | 60 | 4 | - | 6 |
  | `crop_four_bit_perturb` | 10 | 3 | 31 | 55 | 6 | - | 9 |

  The offsets and count columns are from the goldens with suffixes `5_8`, `9_8`,
  `24_8`, `5_10` and `24_10`. A packed row whose start is at or beyond the end
  of the available source bytes is missing. In particular, all the row-2 offsets in the table
  exceed the corresponding five-row source's byte length. This accounts for
  the shorter returns from those sources. The bytes in `*_tall_two_rows` fit
  the row-1 offset `3*S - 2*p` (22, 20 and 18 at depths 1, 2 and 4). This also
  explains the single packed row in `crop_bit` and `crop_mask`: the source stride
  is 4, the data length is 8, and the calculated row-1 starts are 10 and 8.

  An exception occurs in the 4-bit `crop_four_bit_perturb_5_8`,
  `crop_four_bit_perturb_9_8` and `crop_four_bit_perturb_24_8` goldens. The
  packed stride is 3 and the data length is always 5. The first three output
  bytes are the shifted bits from source bytes 0 through 2. Perturbing source
  byte 8 changes the high nibble of output byte 3 to 15; perturbing source
  byte 24 changes its low nibble and the high nibble of output byte 4 to 15;
  perturbing source byte 25 changes the low nibble of output byte 4 to 15.
  Increasing source height leaves these contributions and the five-byte count
  unchanged. In `crop_four_bit_tall_wide_crop`, the width-7 crop has packed
  stride 4 and returns twelve bytes whose shifted rows fit starts 0, 8 and 28.
  Both exceptional layouts have crop height times packed stride greater than
  source stride.

  The 11 additional perturbation goldens vary crop height and stride at source
  height 24. For a crop of height `H` at y 0, the regular case `H*p <= S`
  returns every packed row when the source contains the addressed bytes.
  With zero-based row index `k` starting at 1, the observed starts fit the
  increment `(H+2-k)*S - (H+1-k)*p` from the preceding row's start. This
  generalizes the two- and three-row formulas above. The equality case belongs
  to this regular behavior. The four new regular cases are:

  | Public probe | S | p | H | Zero-based source row starts | Count |
  | --- | --- | --- | --- | --- | --- |
  | `crop_bit_perturb_24_8_w5_h4` | 8 | 1 | 4 | 0, 36, 65, 87 | 4 |
  | `crop_bit_perturb_24_8_w5_h5` | 8 | 1 | 5 | 0, 43, 79, 108, 130 | 5 |
  | `crop_mask_perturb_24_8_w5_h4` | 8 | 2 | 4 | 0, 32, 58, 78 | 8 |
  | `crop_four_bit_perturb_24_9_w5_h3` | 9 | 3 | 3 | 0, 27, 48 | 9 |

  The exception appears when `H*p > S`. Every recorded exception starts its
  second packed row at source offset `S`. Three additional goldens return
  full packed rows despite exceeding that boundary:

  | Public probe | S | p | H | Zero-based source row starts | Count |
  | --- | --- | --- | --- | --- | --- |
  | `crop_mask_perturb_24_8_w5_h5` | 8 | 2 | 5 | 0, 8, 46, 72, 92 | 10 |
  | `crop_four_bit_perturb_24_8_w5_h4` | 8 | 3 | 4 | 0, 8, 36, 54 | 12 |
  | `crop_four_bit_perturb_24_7_w7_h3` | 7 | 4 | 3 | 0, 7, 23 | 12 |

  The four remaining goldens each return a partial packed result. The output
  byte indices and source byte indices here are zero-based, and each ordered
  source pair contributes the high and low nibble of the named output byte,
  respectively:

  - `crop_four_bit_perturb_24_8_w5_h5` returns 11 bytes at stride 3. The first
    three packed rows start at 0, 8 and 41. Output byte 9 takes source bytes
    49 and 65; byte 10 takes bytes 65 and 66.
  - `crop_four_bit_perturb_24_7_w5_h3` returns 5 bytes at stride 3. Its first
    packed row starts at 0, output byte 3 takes bytes 7 and 8, and byte 4 takes
    bytes 8 and 21.
  - `crop_four_bit_perturb_24_9_w7_h3` returns 7 bytes at stride 4. Its first
    packed row starts at 0, output byte 4 takes bytes 9 and 10, byte 5 takes
    bytes 10 and 11, and byte 6 takes bytes 11 and 27.
  - `crop_four_bit_perturb_24_10_w7_h3` returns 7 bytes at stride 4. Its first
    packed row starts at 0, output byte 4 takes bytes 10 and 11, byte 5 takes
    bytes 11 and 30, and byte 6 takes bytes 30 and 31.

  The six additional width-5 perturbation goldens use y 0, source height 24
  and crop height 6. All have `H*p > S` and start packed row 1 at `S`.
  The three 2-bit cases return all 12 bytes. The 4-bit case where `H*p = 2*S`
  also returns all 18 bytes:

  | Public probe | S | p | Zero-based source row starts | Count |
  | --- | --- | --- | --- | --- |
  | `crop_mask_perturb_24_8_w5_h6` | 8 | 2 | 0, 8, 52, 84, 110, 130 | 12 |
  | `crop_mask_perturb_24_9_w5_h6` | 9 | 2 | 0, 9, 60, 97, 127, 150 | 12 |
  | `crop_mask_perturb_24_10_w5_h6` | 10 | 2 | 0, 10, 68, 110, 144, 170 | 12 |
  | `crop_four_bit_perturb_24_9_w5_h6` | 9 | 3 | 0, 9, 54, 63, 96, 117 | 18 |

  In all three 2-bit six-row cases, the numbers of source bytes skipped between
  the end of one packed row and the start of the next are `(S-p)` times
  1, 7, 5, 4, 3 in order. The earlier `crop_mask_perturb_24_8_w5_h5` gives
  multipliers 1, 6, 4, 3. The full-length 4-bit six-row case gives multipliers
  1, 7, 1, 5, 3.

  The other two goldens return partial packed data, with the nibble contributions
  described using the same zero-based indices as above:

  - `crop_four_bit_perturb_24_8_w5_h6` returns 8 bytes at stride 3. The first
    two packed rows start at 0 and 8. Output byte 6 takes source bytes 16 and 17;
    byte 7 takes bytes 17 and 48.
  - `crop_four_bit_perturb_24_10_w5_h6` returns 11 bytes at stride 3. The first
    three packed rows start at 0, 10 and 62. Output byte 9 takes source bytes
    72 and 73; byte 10 takes bytes 73 and 102.
  The four further perturbation goldens return full packed rows:

  | Public probe | S | p | H | Zero-based source row starts | Count |
  | --- | --- | --- | --- | --- | --- |
  | `crop_four_bit_perturb_24_9_w5_h7` | 9 | 3 | 7 | 0, 9, 18, 69, 78, 111, 132 | 21 |
  | `crop_four_bit_perturb_24_9_w5_h8` | 9 | 3 | 8 | 0, 9, 18, 75, 84, 123, 150, 171 | 24 |
  | `crop_four_bit_perturb_24_8_w7_h5` | 8 | 4 | 5 | 0, 8, 16, 44, 60 | 20 |
  | `crop_four_bit_perturb_24_8_w7_h6` | 8 | 4 | 6 | 0, 8, 16, 48, 56, 76 | 24 |

  Together with the earlier perturbation mappings, these results fit a single
  read model. Set the requested length to the remaining packed byte count `N`,
  initially `H*p`. From the current source position, take a span of `N` source
  bytes, copying at most `p` bytes from each `S`-byte row. Each complete packed
  row is shifted by the crop's bit offset, with zero bits entering the last byte.
  After the span's complete rows, advance past the last source row by
  `(N/p)*(S-p)` additional bytes, reduce `N` by the packed bytes produced, and
  repeat. Here `N/p` is integer division. If the span ends within the first
  `p` bytes of a source row, its partial bytes are followed by the bytes at
  the end of the span plus `(N/p)*(S-p)`. Shift the resulting row by pairing
  adjacent bytes, omit the final byte, and end the read. This accounts for the
  partial four-bit mappings above as well as the new multiple-span full rows.
  The model is inferred from the recorded mappings and lengths.

- U17. `copy_srgb` and `copy_gray` change the name to kCGColorSpaceSRGB and
  kCGColorSpaceGenericGrayGamma2_2 respectively, preserving the samples and layout.
  `copy_mismatch` and `copy_mask_space` give nil. `copy_alpha` has no source;
  `copy_alpha_snapshot` produces a mask with alphaInfo.none and no color space from the
  alphaOnly gray context (see U19). Its color-space copy returns nil, as documented for
  masks and observed in `copy_mask_space`. The ordinary gray image in `copy_gray` has a
  color space and copies successfully. Neither alphaOnly construction attempt produces an
  image whose actual alphaInfo is alphaOnly (see "Not probed").
- U18. For the 5-by-4 RGBA source, `crop_fractional` gives 2-by-2 starting at byte 1;
  `crop_left` 2-by-2 starting at 25; `crop_right` 1-by-2 starting at 41;
  `crop_top` 3-by-1 starting at 5; `crop_bottom` 3-by-1 starting at 77;
  `crop_negative` 2-by-2 starting at 29. `crop_touch`, `crop_outside`, `crop_zero_width`,
  `crop_null` and `crop_zero` return nil. `crop_infinite` returns the whole 5-by-4 image and
  all 96 bytes. `crop_zero_fraction` gives 1-by-1 with bytes 1 through 4.
  `crop_nan` (NaN x, y 0, width and height 2) succeeds with size 5-by-2 and bytes 1 through 44;
  it spans the source width in that case.

Snapshots

- U19. All eight `snapshot_rgba_*`, `snapshot_bgra_*`, `snapshot_skip_*` and `snapshot_gray_*`
  goldens create the context and image, keep the context stride, and read all bytes including
  padding. Automatic stride is 32 for each; explicit stride is 16 for RGB and 8 for gray.
  Alpha and bitmap flags are respectively 1/1, 2/8194, 5/5 and 0/0. All are non-masks,
  shouldInterpolate true, default intent, nil decode and nil utType.
  `copy_alpha_snapshot` records the alphaOnly gray context's 3-by-2 snapshot as a mask
  with no color space, alphaInfo.none, bitmap flags, byte order and pixel format all 0,
  decode [1, 0], shouldInterpolate true, default intent and nil utType. Its layout is
  [8,8,5], and all ten source bytes (1 through 10) are preserved.
- U20. `snapshot_fill_read`, `snapshot_fill_unread`, `snapshot_memory_read`,
  `snapshot_memory_unread`, `snapshot_caller_read` and `snapshot_caller_unread` keep the
  original 32 bytes after the change, regardless of whether the image bytes were read earlier.
- U21. `snapshot_equality` records false for both equality and identity, and bytes 1 through 8
  after the context is gone.

Data providers

- U22. `provider_empty` and both `provider_memory_0_*` return nil, with nil data. `provider_bytes`
  and `provider_single` return the initial bytes on both reads.
  `provider_data_slice` records input start index 10, returned start index 0,
  count 36 and bytes 10 through 45. `crop_provider_data_slice` records a successful
  crop with bytes 26 through 45, preserving the source row stride and addressing
  bytes relative to the slice's beginning.
- U23. Both `provider_memory_8_true` and `provider_memory_8_false` read provider.data
  before dropping the provider and record no release before the pool drains, then one release
  with size 8 and matching data pointer (the callback receives the info needed to access its
  state). The zero-size variants never call release. `provider_memory_8_unread` records
  zero releases before dropping the provider, then one immediately after dropping it,
  with size 8 and matching data pointer, and still one after the pool drains. Thus the
  deferral until pool drain in the tested cases occurs only after a read of provider.data.
  `memory_image_false`
  and `memory_image_true` record no release while the image exists, one after the image goes,
  and still one after the earlier Data is gone. In the true variant that earlier Data retains
  the original bytes.
- U24. `provider_bytes`, `provider_single`, `provider_filename_file` and `provider_url_file`
  have non-nil info. `provider_memory_8_*` report info different from the passed pointer;
  `memory_nil_info` is non-nil even for nil input. `direct_position`, `direct_pointer`,
  `direct_both` and `sequential_reads` match their passed info; `direct_nil_info` and
  `sequential_nil_info` return nil info. `sequential_missing_rewind` reports different info.
- U25. `direct_pointer` and `direct_both` call nothing at creation, then pointer once on first
  read, reuse it on the second, and releasePointer followed by releaseInfo after the pool.
  `direct_position` requests (0,8) on each read, then releaseInfo when the provider goes.
  `direct_short` repeats at (0,8), (2,6), (4,4), (6,2) on each read and returns all eight bytes.
  `direct_nil_pointer` returns nil on each read with three pointer calls per read, then releaseInfo.
  `direct_neither`, `direct_version` and `direct_negative` give nil without calling callbacks.
- U26. `sequential_reads` and `sequential_missing_skip` call nothing at creation and on each
  read log rewind, get(65536), get(65528), rewind, returning bytes 10 through 17.
  `sequential_missing_rewind` obtains those bytes and releases info during creation, with no
  later calls for reads. `sequential_missing` gives nil without calls.
- U27. `direct_image` and `sequential_image` call nothing during provider or image creation.
  The image reads bytes 10 through 17. The direct provider logs position(0,8), the sequential
  one logs rewind, get(65536), get(65528), rewind.
- U28. `direct_image` and `sequential_image` release info once after the image goes, with no
  release at the earlier provider drop. The U25 and U26 failed initializers log no release.
  `sequential_missing_rewind` is an exception to retaining info until destruction, as above.
- U29. `provider_filename_absent`, `provider_filename_folder`, `provider_url_absent` and
  `provider_url_folder` give nil. `provider_filename_file` and `provider_url_file` return
  [5,13,27], as do `provider_filename_remove`, `provider_filename_rewrite`, `provider_url_remove`
  and `provider_url_rewrite` after changing the file before the first read.
- U30. `callback_defaults` records versions [0,0] and all four function members nil in both structs.
- U31. `cf_roundtrip` confirms the five casts compile with Foundation, preserves [2,7,19] and
  https://example.invalid/a, and records true for CFData equality and hash agreement.

On the target `CFData` and `CFMutableData` are imported reference types bridged with `NSData` and
`NSMutableData` (ADR-0298), so a provider made of one retains it and reads it at each use (U14), and
its `data` is that object. `CFURL = URL` stays an alias; the remaining reflected-name differences are
listed in the area's known gaps.

## Not probed

Each is "Unspecified: confirm with a probe"; the inputs named would settle it.

- A provider's mutable data whose length changes after the provider or an image is made: append to it,
  or shorten it below what the image needs, then read `data` and the image's pixels. The target reads
  the object as it is at each use; drawing takes bytes past its end as zero.
- Whether `data` of a provider made of a `CFData` is that object or a copy: compare `===`.
- CMYK, indexed and Lab images: their spaces have no entries yet (`docs/known-gaps.md`,
  CoreGraphics/CGColor). One image per layout once they do.
- U17, `copy(colorSpace:)` when the source's actual alphaInfo is alphaOnly. The raw initializer
  and the bitmap-context snapshot do not produce such a source in the recorded cases. Both
  documented Swift constructors require a nonoptional CGColorSpace (see their declarations
  in api-docs and [new] and [Qctx]), so passing a nil space is unavailable through these APIs.
  The other raw constructor creates an image mask, for which [alpha] documents alphaInfo.none,
  confirmed by `mask_8_8`. No documented construction route within this area's scope is
  known to produce the required source. A public route that does so would allow recording
  the actual source alpha mode, copy existence, properties and bytes.
- Images whose size in bytes overflows or cannot be allocated: `bytesPerRow * height` just above
  `Int.max`.
- A `releaseData`, pointer or position function that returns more bytes than asked.
- Use from several threads at once.
- What `decode`, `shouldInterpolate`, the intent and each format do to pixels when drawn:
  `CoreGraphics/ImageDrawing` and `CoreGraphics/ClipMasks`.

## Holdout coverage

The independent probes vary raw format dimensions, padding and bytes, candidate valid and invalid
creation arguments, mask samples, crop rectangles, color-space copies, provider bytes and
identity relationships, decode arrays, and bitmap snapshot bytes. Each of these behaviors is
also observed by public probes. Callback lifecycle and file-provider behavior are public
coverage.
