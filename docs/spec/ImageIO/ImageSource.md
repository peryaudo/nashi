<!-- SPDX-License-Identifier: Apache-2.0 -->
# ImageIO/ImageSource

Spec memo for `CGImageSource` reading PNG, JPEG, GIF and WebP data (PROMPT.md §7.6 step 2, a
baseline area: nothing under `Sources/`). Documentation summaries are in our own words. The oracle
has not run for this area: no answer below is an observation.

## Sources

Fetched 2026-12-18 from developer.apple.com (the JSON form of each reference page), at most one page
per second. `IO` is https://developer.apple.com/documentation/imageio, `CF` is
https://developer.apple.com/documentation/corefoundation, `UT` is
https://developer.apple.com/documentation/uniformtypeidentifiers/uttype-swift.struct.

| Tag | Page |
|---|---|
| [S] | IO/cgimagesource |
| [data] | IO/cgimagesourcecreatewithdata(_:_:) |
| [inc] | IO/cgimagesourcecreateincremental(_:), IO/cgimagesourceupdatedata(_:_:_:) |
| [image] | IO/cgimagesourcecreateimageatindex(_:_:_:) |
| [thumb] | IO/cgimagesourcecreatethumbnailatindex(_:_:_:) |
| [primary] | IO/cgimagesourcegetprimaryimageindex(_:) |
| [id] | IO/cgimagesourcegettypeid() |
| [type] | IO/cgimagesourcegettype(_:), IO/cgimagesourcecopytypeidentifiers() |
| [count] | IO/cgimagesourcegetcount(_:) |
| [props] | IO/cgimagesourcecopyproperties(_:_:), IO/cgimagesourcecopypropertiesatindex(_:_:_:) |
| [status] | IO/cgimagesourcegetstatus(_:), IO/cgimagesourcegetstatusatindex(_:_:) |
| [enum] | IO/cgimagesourcestatus, with its six case pages and `init(rawValue:)` |
| [hint] | IO/kcgimagesourcetypeidentifierhint |
| [cache] | IO/kcgimagesourceshouldcache, IO/kcgimagesourceshouldcacheimmediately |
| [float] | IO/kcgimagesourceshouldallowfloat |
| [make] | IO/kcgimagesourcecreatethumbnailfromimageifabsent, IO/kcgimagesourcecreatethumbnailfromimagealways |
| [max] | IO/kcgimagesourcethumbnailmaxpixelsize |
| [turn] | IO/kcgimagesourcecreatethumbnailwithtransform |
| [sub] | IO/kcgimagesourcesubsamplefactor |
| [P] | IO/image-properties and IO/individual-image-properties, with the pages of the keys in Scope |
| [gif] | IO/gif-image-properties, with the pages of its keys |
| [jfif] | IO/jfif-image-properties, with the pages of its keys |
| [png] | IO/png-image-properties, with the pages of the keys in Scope |
| [webp] | IO/webp-data, with the pages of its keys |
| [late] | IO/kcgimagepropertyimageindex, IO/kcgimagepropertypngpixelsaspectratio, IO/kcgimagepropertypngtransparency |
| [tiff] | IO/tiff-image-properties, with the pages of the five keys in Scope |
| [exif] | IO/exif-dictionary-keys, with the pages of the four keys in Scope |
| [orient] | IO/cgimagepropertyorientation, with its eight case pages and `init(rawValue:)` |
| [guide] | https://developer.apple.com/library/archive/documentation/GraphicsImaging/Conceptual/ImageIOGuide/imageio_source/ikpg_source.html (archived Image I/O Programming Guide) |
| [CFx] | CF/cfarray, CF/cftypeid, CF/cfdictionary, CF/cfboolean, CF/cfnumber |
| [UT] | UT/png, UT/jpeg, UT/gif, UT/webp |

## Scope

The 149 entries of `api-docs/ImageIO.json` with `"area": "ImageIO/ImageSource"`:

- `CGImageSource` and 14 functions: creation from data, the incremental source and its update, image
  and thumbnail at an index, primary index, type ID, type, supported types, count, container and
  image properties, the two statuses.
- `CGImageSourceStatus` and `CGImagePropertyOrientation`, whole.
- Nine option keys: the hint, the two cache keys, float, the four thumbnail keys, subsampling.
- 83 property keys and color model values: the common ones ([P]), and those of the GIF, JFIF, WebP
  and PNG dictionaries ([gif], [jfif], [webp], [png], [late]); of TIFF the dictionary, orientation,
  the two resolutions and the unit; of Exif the dictionary, color space and the two dimensions.
- `CFArray` and `CFTypeID`, as names the signatures need. `CFDictionary` and `CFString` have entries
  from `CoreGraphics/CGColor`, `CFData` gets them from `CoreGraphics/CGImage`.

How the entries were transcribed: signatures and availability are what each page states, and a
platform without a version is left out; `==`, `hash(into:)`, `hashValue` and `rawValue` carry
`requirementOf` and the protocol's page. Every entry but the conformances has a compile probe of its
own. `SendableMetatype` has no entry.

Not in this area: `CGImage` as a value and its layouts (`CoreGraphics/CGImage`), drawing it
(`CoreGraphics/ImageDrawing`), writing files and the PNG filter constants
(`ImageIO/ImageDestination`), and what `docs/known-gaps/ImageIO/ImageSource.md` lists.

## Documented behavior

Creation [data] [hint] [S]
- The source reads a `CFData`; the options dictionary may be nil. The result is optional; no page
  says for which data or options it is nil.
- The hint is a type identifier given as a best guess, in the options at creation.

Type, count, primary index [type] [count] [primary] [id] [UT]
- The type is the uniform type identifier of the container, which may differ from that of the images
  inside. It is optional. The identifiers of the four formats are `public.png`, `public.jpeg`,
  `com.compuserve.gif` and `org.webmproject.webp`.
- The supported types are given as an array of identifiers.
- The count leaves thumbnails out.
- The primary index is 0 for every format but HEIF.
- The type ID is the Core Foundation type number of the class. It may change between releases and is
  not to be stored [CFx].

Status [status] [enum] [guide]
- Both functions work on any source and are of most use on an incremental one. The cases mean:
  complete, not complete, header being read, unknown type, invalid data, unexpected end.
- The page of the status at an index says an invalid index gives NULL, which the type cannot express
  (U9).

Properties [props] [P]
- The container's dictionary holds what applies to the whole, such as the file size [guide], and not
  necessarily to any one image. An image's dictionary holds its own. Both are optional; an invalid
  index gives nil.
- Values have Core Foundation types: numbers, booleans, strings, arrays, dictionaries. The format
  dictionaries are nested under their keys.
- Common keys: pixel width and height, DPI in both directions, bits per color sample, color model
  (one of four constants), profile name if known, alpha, indexed samples, float samples, orientation
  (a number with the TIFF and Exif meaning). The pages do not say which keys are present when the
  data does not state the fact.
- The keys of iOS 11 (file contents dictionary, image count, images, width, height, bytes per row,
  named color space, pixel format, primary image, thumbnail images) describe the file and each image
  in it. No page says which call returns them.

Timing of sequences [gif] [png] [webp]
- Delays are seconds in floating point. There is a clamped key and an unclamped one; the clamped one
  raises a smaller value to 100 ms for GIF and WebP and to 50 ms for APNG.
- The loop count of APNG is a number of plays with 0 for endless. For GIF it is worded as repeats,
  for WebP as plays; neither page explains 0.
- The frame info array holds one dictionary of timing per image. The canvas keys are the size of the
  main image.

Images [image] [cache] [float] [sub]
- The index starts at 0. An invalid index or an error gives nil.
- Caching of the decoded image is on by default on 64-bit systems. Immediate caching is off by
  default, and then decoding waits until the image is drawn.
- Float samples are off by default, and matter only to formats that can hold them.
- The subsample factor is the number 2, 4 or 8, for JPEG, HEIF, TIFF and PNG only. When the image
  does not support the factor, a larger or the full image comes back.

Thumbnails [thumb] [make] [max] [turn] [guide]
- "If absent" makes a thumbnail from the full image only if the data has none; "always" makes one
  regardless. Both are off by default. Without a maximum size the result has the full size.
- The maximum pixel size limits both width and height.
- The transform option turns and scales the thumbnail to the orientation and pixel aspect ratio of
  the full image. It is off by default.

Incremental sources [inc] [guide]
- The source starts empty. Each update passes all the data so far, not only the new part, and says
  whether the data is complete. An image may be asked for before the end, to draw the part received.
  The status at the index tells when the image is complete.

Orientation [orient]
- A case names how the stored pixels lie relative to the intended display. The page gives the raw
  value 5 for `leftMirrored`, says the values are those of TIFF and Exif, and that they differ from
  those of `UIImage.Orientation`.
- With `w` by `h` stored pixels `E(column, row)`, counted from the first stored row, the displayed
  pixel `D(x, y)` from the top left is as below. The table is derived here from where each page puts
  the origin and the axes.

| Case | D(x, y) | Displayed size |
|---|---|---|
| `up` | E(x, y) | w × h |
| `upMirrored` | E(w-1-x, y) | w × h |
| `down` | E(w-1-x, h-1-y) | w × h |
| `downMirrored` | E(x, h-1-y) | w × h |
| `leftMirrored` | E(y, x) | h × w |
| `right` | E(y, h-1-x) | h × w |
| `rightMirrored` | E(w-1-y, h-1-x) | h × w |
| `left` | E(w-1-y, x) | h × w |

## How the probes get inputs and record

- Every input is a byte array in the probe, encoded by the probe author with free tools on Linux. No
  file of Apple's, and no bytes ImageIO encoded. State in a comment the tool, the size and the colors.
- Images are small, but larger than 8 by 8 for JPEG and lossy WebP, with flat areas of at least 16 by
  16 so that a sample stays 4 pixels or more from any color edge. Use four quadrants of different
  colors with unequal red, green and blue and unequal width and height, so that a flip, a turn or a
  channel swap shows.
- A property dictionary is recorded whole, recursively, under the key strings the dictionary itself
  holds, with booleans kept as booleans. A probe that looks up only expected keys would miss the
  others.
- Pixels are recorded two ways, with separate keys. (a) The image is drawn at its own size into an
  RGBA, 8-bit, `premultipliedLast` context in sRGB, and samples are recorded with `.sample`. (b) The
  image's own layout: width, height, bits per component and pixel, bytes per row, alpha info, bitmap
  info, color space name and model, and the bytes of one pixel per quadrant from its data provider.
- Samples of JPEG and lossy WebP carry the rounding of the decoder. Choose colors and quality so that
  the candidate answers differ by far more than 2/255.
- The text of a type ID is never recorded, only whether it is equal or different.
- An option whose effect is memory or time only is probed by its results being unchanged.

## Unspecified: confirm with a probe

Names and values
- U1. UIKit import visibility. ADR-0255 leaves the question of ImageIO's re-export by UIKit open.
  Add a public compile probe that imports UIKit and ProbeKit, with no explicit ImageIO import, and
  references `CGImageSource.self` by its unqualified name. Compare its oracle build result with the
  ordinary compile probe of the type, which imports ImageIO explicitly. Both building establishes
  that the name is visible through UIKit alone. If the UIKit-only probe is rejected while the
  explicit import builds, record the diagnostic here as the oracle observation and repair the
  rejected probe to use the explicit import. The target's re-export decision must follow that
  observation.
- U2. The raw values of the six status cases and of the eight orientations (1 to 8 in the order of
  the table above, or another order). What `init(rawValue:)` gives for a number no case has, nil or a
  value that keeps it: for the status a number above and one below all cases, for the orientation 0
  and 9.
- U3. The string each of the 92 key and value constants holds. No rule generates them, and an app may
  pass the literal string, so the domain must be recorded whole, one entry per constant.
- U4. What `String(reflecting:)` gives for the types `CGImageSource`, `CGImageSourceStatus`,
  `CGImagePropertyOrientation`, `CFArray`, and for a status value.
- U5. The array of supported types: recorded whole, in order and sorted, because no rule generates
  it; separately whether it has each of the four identifiers, whether an identifier occurs twice, and
  whether two calls agree.
- U6. Whether two sources made from the same data are equal, and whether a source is equal to itself
  with the same hash. Whether `CFGetTypeID` of a source equals `CGImageSourceGetTypeID()` and differs
  from that of a `CFData`.

Creation, type, status
- U7. For each of these as data: nil or a source, and then type, count, status, status at 0, container
  properties, properties at 0, image at 0. Empty data; one byte; text; 64 zero bytes; only the
  signature of each format; each format cut inside the header, in the middle of the pixel data, and
  one byte short; a valid file followed by extra bytes; a PNG with one wrong CRC in the header chunk
  and one with a wrong CRC in the pixel data; a PNG stating a width of 0.
- U8. For a whole file of each format the same list: status complete at once, or only after an image
  was asked for. Record the status before and after the image is made.
- U9. An index of -1, of the count, and of `Int.max`: for status the case (the page says NULL), for
  properties, image and thumbnail nil or a result.
- U10. The hint: the right one, the wrong one of the four, an unknown string and an empty string, each
  with whole data, and the right one with data too short to recognize. Whether the hint changes the
  type reported, or makes creation fail. A value that is not a string.
- U11. Options that mean nothing: an empty dictionary, an unknown key. Same results as nil or not.
- U12. Whether the source keeps its own copy: create it from mutable data, change the data, then ask
  for an image not yet decoded. Old or new pixels.

Properties
- U13. The whole container dictionary for one file of each format, and for a sequence in GIF, APNG and
  WebP: which of the keys of [P] appear, whether the file size counts all bytes given (with extra
  bytes at the end too), and what the format dictionary holds there. Nil, empty or filled for an
  incremental source without data.
- U14. The whole image dictionary for PNG: 8-bit RGB, 8-bit RGBA, 8-bit gray, gray with alpha, 16-bit
  RGB, 1-bit gray, palette without and with transparency, interlaced. Which keys are absent (alpha
  and indexed as false, or no key), whether the depth of a palette is that of the index or the color.
- U15. PNG ancillary chunks, one per file so that effects can be told apart: `gAMA`, `cHRM`, `sRGB`
  with each of its four intents, `pHYs` in meters and with unit 0, with unequal directions, `tRNS`,
  `eXIf` with an orientation, and `tEXt` with each of the ten keywords of the descriptive keys, plus
  an unknown keyword, and `iTXt` outside ASCII. The key and value each gives, its type (number or
  string), the DPI derived from `pHYs` (exact or rounded), and where a file states no resolution, 72
  or no key.
- U16. The whole image dictionary for JPEG: JFIF baseline RGB, gray, progressive, CMYK, and one with
  no JFIF segment. JFIF density with units 0, 1 and 2 and the DPI from it; the version as a number or
  an array; `IsProgressive` false or absent; whether an Exif or TIFF dictionary appears when the file
  has no Exif; and the profile name with no ICC profile.
- U17. JPEG with Exif: orientations 1 to 8, and the invalid 0 and 9; whether the orientation shows at
  the top level, in the TIFF dictionary or both; whether the pixel sizes stay those stored. Where the
  JFIF and the TIFF resolution differ, which gives the DPI. Exif dimensions that contradict the real
  size: which wins at the top level.
- U18. The whole image dictionary for GIF, still and animated: the size of a frame smaller than the
  canvas (its own or the canvas's), alpha with and without a transparent index, depth, the color map
  key and its type, the global color map flag with and without a global map.
- U19. The whole image dictionary for WebP: lossy, lossless with and without alpha, animated with a
  frame smaller than the canvas.
- U20. Delays. For GIF 0, 1, 2, 5, 9, 10, 11 and 50 hundredths and no graphic control block; for APNG
  and WebP 0, 10, 49, 50, 51, 99, 100 and 110 ms, and for APNG a denominator of 0. The clamped and the
  unclamped value of each. The candidates for a short delay: the stated minimum (100 or 50 ms), the
  value unchanged, or 100 ms for all short ones under some other threshold.
- U21. The loop count for GIF without the loop extension, with 0, 1 and 3; APNG and WebP with 0, 1 and
  3: the stored number, one more, or no key; and whether it is in the container, the image or both.
- U22. Whether the frame info arrays and the canvas sizes appear in the container or the image, and
  the keys inside each frame's dictionary.
- U23. Whether the cache, float and subsample options change the property dictionary, in particular
  the pixel sizes with a subsample factor.

Images
- U24. Pixels (a) and layout (b) for each file of U14, U16, U18 and U19. Candidates for (b): the
  samples as stored (gray stays gray, 16-bit stays 16, palette stays indexed), or 32 bits RGB for all;
  alpha straight, premultiplied or skipped; and the color space when the file names none.
- U25. Straight alpha: pixels with alpha 128 and 0 and non-zero colors in PNG, lossless WebP. In (b),
  whether the color under alpha 0 survives.
- U26. Frames of a sequence. Two frames, the second smaller than the canvas and offset: whether the
  image at index 1 has the canvas size with the first frame underneath, or only its own rectangle.
  The disposal methods keep, background and previous, each with a third frame that shows it, for GIF,
  APNG and WebP, and the two blend modes of APNG and WebP. Whether the answer depends on asking for
  the frames in order: ask for the last first.
- U27. An APNG whose default image is not part of the animation: the count, and what index 0 is.
- U28. The cache options true and false, and the float option, with a PNG of 8 and of 16 bits: whether
  the pixels or the layout change.
- U29. Subsampling by 2, 4 and 8, and by 1, 3, 16, 0 and -2, of a JPEG, a PNG, a GIF and a WebP of a
  size the factors divide, and of a JPEG and a PNG they do not: the size (rounded up, down or full)
  and the pixels. The page leaves GIF and WebP out.
- U30. Whether the image at an index already carries the Exif orientation turned, or the stored pixels
  (for orientation 6, by size and quadrants).
- U31. Whether two calls for one index give the same image: equal, or only the same pixels.
- U32. The image of a file cut in the middle (U7): nil, or an image of full size, and what the missing
  rows hold.

Thumbnails
- U33. With no options, with both "make" options false, with "if absent", and with "always", on a file
  without an embedded thumbnail, for each format: nil or an image, and its size.
- U34. A JPEG with an Exif thumbnail of another color than the main image: which picture each of the
  four settings of U33 gives, and whether the maximum size then shrinks the embedded one, or replaces
  it by one made from the full image when it is smaller than the maximum.
- U35. The maximum size: 1, half the longer side, a value that makes the shorter side fractional
  (rounded up, down or to nearest; several ratios on both sides of one half, and one so flat that the
  short side falls below 1), exactly the longer side, larger than the image (enlarged or not), 0,
  negative, a fractional number, and a value that is not a number.
- U36. The transform: for orientations 1 to 8 with it true, false and absent, the size and the
  quadrants, against the table above; with a maximum size, whether the limit is applied before or
  after the turn. A PNG with unequal `pHYs` directions: whether the aspect ratio is corrected.
- U37. The pixels of a thumbnail of flat quadrants away from the edges, and its layout (b) compared
  with that of the full image; the thumbnail of a later frame of a sequence.

Incremental sources
- U38. A new source without data: type, count, status, status at 0, container properties, image at 0.
- U39. The result of each length. No rule generates where the answers change, so for one small file
  of each format (two for JPEG, baseline and progressive, and a two-frame GIF) the domain must be
  recorded whole: for every length from 0 to the full size, with `final` false, the type, count, both
  statuses, and whether properties and an image at 0 exist. One source fed with growing data, and a
  fresh source per length, as separate probes: the answers may differ.
- U40. The full data with `final` false, and then again with `final` true: the status of each.
- U41. Cut data with `final` true: the status (incomplete, unexpected end or invalid). Data after a
  `final` update: ignored or taken. Data shorter than before, and data of another format than before.
- U42. Only the new part passed instead of all the data, against the rule of the page: the status.
- U43. The partial image: its size, the rows received, and the value of the rows not received, for a
  baseline JPEG, a PNG and an interlaced PNG cut at half. Whether an image made before an update
  changes after it.
- U44. An update on a source made from data, not incremental: no effect, a change, or the end of the
  process.
- U45. The hint and the other options of U10 given to the incremental source.

An index, number or type outside the documented range may end the process. Each such input gets a
probe of its own, so that one that stops does not hide the others. Of such an end only the
precondition and the probes that bound it are recorded here.

## Not probed

- Memory use, decoding time, and when decoding happens: no public value shows it.
- Images of thousands of pixels, and whether a decoder limits the size.
- ICC profiles other than sRGB, and the color conversion they need. A profile file with a free license
  and samples from a drawn image would settle the arithmetic.
- JPEG with 12 bits or arithmetic coding, lossless JPEG.
- Exif keys beyond those in Scope, GPS, IPTC, maker notes and XMP: a JPEG with one tag each, its
  dictionary recorded whole.
- Use from several threads.

## Probe coverage

The compile probes exercise the named declarations and UIKit import visibility. Public
probes record the constant strings, enum values, supported identifiers, source identity,
container and image dictionaries, decoded image layout and drawn samples, thumbnail
creation and sizing, and incremental status transitions. The holdout set samples the
same source, property, decode, thumbnail and incremental-final behaviors with alternate
dimensions and encodings. Its full account is under `conformance/holdout/`.

Public probes now distinguish the embedded JPEG thumbnail from the full image by color,
with maximum sizes below and above the embedded dimensions. They cover conflicting Exif
resolution and dimensions, JPEG without JFIF, GIF without a global color map, and offset
GIF and WebP frames. Animation probes sample inside the middle patch, inside the final
patch, and outside both. Explicit APNG and GIF frame rectangles leave the middle patch
untouched by the last frame and exercise background and previous disposal. Translucent
APNG and WebP patches distinguish source and over blending. Odd JPEG and PNG dimensions
exercise subsampling rounding at factors 2, 4 and 8. Progressive JPEG and two-frame GIF
prefix probes cover every length, fresh and growing. The partial PNG cuts include complete
scanlines (all even rows for Adam7), and the JPEG cut is inside the entropy scan after
received bands. These additions await oracle observations; the remaining incremental
update permutations still need coverage.

## Oracle results

Pending. No probe of this area has run, and UIKit-only visibility (U1) has not been observed.

## Target implementation

`Sources/UIKit/UIKit.swift` will re-export ImageIO if U1 establishes that
visibility on the simulator.
`UIKitImportTests.testImportImageIOResolvesOnTarget` passed with the target
frameworks built by `make build`. It verifies the explicit import; the
UIKit-only visibility of a public ImageIO declaration awaits U1.
