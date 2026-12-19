<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/CGImage

Spec memo for `CGImage` and `CGDataProvider` as values (PROMPT.md §7.6 step 2, a baseline area:
nothing under `Sources/`). Documentation summaries are in our own words. No golden of this area
exists yet, so this memo states no oracle answer of its own; every open point is under
"Unspecified". Goldens of other areas are cited by name where they bear on a point.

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

The 129 entries of `api-docs/CoreGraphics.json` with `"area": "CoreGraphics/CGImage"`:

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
`deprecatedAt`, and is not deprecated for the oracle's SDK. Each entry has a compile probe of its
own. `Copyable`, `Escapable` and `SendableMetatype` have no entries.

Not in this area: masking (`masking(_:)`, `copy(maskingColorComponents:)`) and what a mask does when
drawn (`CoreGraphics/ClipMasks`), drawing (`CoreGraphics/ImageDrawing`), and what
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

## Unspecified: confirm with a probe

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
  1-bit image starting inside a byte, and a crop of a mask.
- U17. `copy(colorSpace:)` from device RGB to sRGB and from device gray to gamma 2.2 gray: bytes
  unchanged or converted, and the space returned. To a space with another number of components and on a
  mask: nil, as documented. On an `alphaOnly` image: nil or not.
  The first oracle run recorded no source image in `format_alpha_gray` or `copy_alpha`.
  The latter now records source existence explicitly. `copy_alpha_snapshot` attempts the same
  question with a bitmap context and records its existence and the snapshot's alpha mode.
  If neither route produces an alpha-only source, this part of U17 cannot be reached by those
  constructors; a nil copy in that situation gives no answer about copying an alpha-only image.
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

## Not probed

Each is "Unspecified: confirm with a probe"; the inputs named would settle it.

- CMYK, indexed and Lab images: their spaces have no entries yet (`docs/known-gaps.md`,
  CoreGraphics/CGColor). One image per layout once they do.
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
