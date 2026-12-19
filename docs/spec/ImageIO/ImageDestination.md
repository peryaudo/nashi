<!-- SPDX-License-Identifier: Apache-2.0 -->
# ImageIO/ImageDestination

Spec memo for `CGImageDestination` writing PNG and JPEG (PROMPT.md §7.6 step 2, a baseline area:
nothing under `Sources/`). Documentation summaries are in our own words. The oracle has not run for
this area. What is cited from `ImageIO/ImageSource` is in the goldens of that area.

## Sources

Fetched 2026-12-19 from developer.apple.com (the JSON form of each reference page), at most one page
per second. `IO` is https://developer.apple.com/documentation/imageio.

| Tag | Page |
|---|---|
| [D] | IO/cgimagedestination |
| [data] | IO/cgimagedestinationcreatewithdata(_:_:_:_:) |
| [url] | IO/cgimagedestinationcreatewithurl(_:_:_:_:) |
| [add] | IO/cgimagedestinationaddimage(_:_:_:) |
| [from] | IO/cgimagedestinationaddimagefromsource(_:_:_:_:) |
| [set] | IO/cgimagedestinationsetproperties(_:_:) |
| [fin] | IO/cgimagedestinationfinalize(_:) |
| [types] | IO/cgimagedestinationcopytypeidentifiers() |
| [id] | IO/cgimagedestinationgettypeid() |
| [quality] | IO/kcgimagedestinationlossycompressionquality |
| [back] | IO/kcgimagedestinationbackgroundcolor |
| [date] | IO/kcgimagedestinationdatetime |
| [thumb] | IO/kcgimagedestinationembedthumbnail |
| [max] | IO/kcgimagedestinationimagemaxpixelsize |
| [share] | IO/kcgimagedestinationoptimizecolorforsharing |
| [orient] | IO/kcgimagedestinationorientation |
| [filter] | IO/png-image-properties, IO/kcgimagepropertypngcompressionfilter, IO/imageio_png_no_filters, and IO/imageio_png_filter_ followed by none, sub, up, avg and paeth |
| [mdata] | https://developer.apple.com/documentation/corefoundation/cfmutabledata |
| [guide] | https://developer.apple.com/library/archive/documentation/GraphicsImaging/Conceptual/ImageIOGuide/ikpg_dest/ikpg_dest.html (archived Image I/O Programming Guide) |

## Scope

The 31 entries of `api-docs/ImageIO.json` with `"area": "ImageIO/ImageDestination"`:

- `CGImageDestination` with its two conformances and their three members, and eight functions:
  creation with data and with a URL, adding an image and an image of a source, setting properties,
  finalizing, the supported types, the type ID.
- Seven option keys: quality, background color, date and time, embedded thumbnail, maximum pixel
  size, color for sharing, orientation.
- `kCGImagePropertyPNGCompressionFilter` and the six filter constants.
- `CFMutableData` with its two conformances, as a name a signature needs. Its members come from
  `CFData`, which has entries from `CoreGraphics/CGImage`.

How the entries were transcribed: signatures and availability are what each page states, and a
platform without a version is left out; `==`, `hash(into:)` and `hashValue` carry `requirementOf`
and the protocol's page. Every entry but the conformances has a compile probe of its own.

The property keys an image is written with are entries of `ImageIO/ImageSource`. What is left out,
and why, is in `docs/known-gaps/ImageIO/ImageDestination.md`.

## Documented behavior

Creation [data] [url] [D]
- A destination writes to mutable data or to a URL. The caller gives the type identifier of the file
  and how many images it will hold, thumbnails not counted. The options are reserved and are to be
  nil. The result is nil on an error; no page says which errors.
- Data already at the URL is overwritten.
- `CFMutableData` and `NSMutableData` may be used for each other [mdata].

Types [types] [id]
- The supported types are an array of uniform type identifiers. The type ID is the Core Foundation
  type number of the class.

Adding [add] [from] [guide]
- An image is added with an optional dictionary. It may hold image properties (those a source
  reports) and the option keys of this area.
- Adding more images than declared logs an error. No page says what becomes of the file.
- An image added from a source inherits the properties the source has. The dictionary adds to them or
  changes them; a null value removes one. The page speaks of NULL for an invalid index, though the
  function returns nothing (U16).
- Several images are added by repeated calls, in formats that hold several. The guide does this with
  PNG to write an animation: the loop count is in the PNG dictionary of the destination's properties,
  the delay in the PNG dictionary of each frame. Its listing passes keys and values in exchanged
  places, so it shows the intent and not working code.

Properties of the destination [set]
- The dictionary applies to all images of the destination. No page says how it combines with the
  dictionary of one image, nor whether it may be set after images were added.

Finalizing [fin]
- It writes everything and says whether that succeeded. The output is not valid before, and nothing
  can be added after.

Option keys
- Quality: a number from 0 (most compression) to 1 (lossless where the format can) [quality].
- Background color: used when the image has alpha and the format has none, as JPEG. The value is a
  `CGColor` without an alpha component; the default is white [back].
- Date and time: a string in the Exif or the ISO 8601 form, or data; it goes into the date fields of
  the metadata [date].
- Embedded thumbnail: a Boolean for JPEG and HEIF, false by default [thumb].
- Maximum pixel size: a number both sides have to fit in; without it the size is kept [max].
- Color for sharing: a Boolean, false by default; true converts the colors for older devices
  [share]. The page does not name the color space.
- Orientation: an integer from 1 to 8 with the Exif meaning [orient].
- PNG filter: a number, the bitwise OR of filter constants; other formats ignore it [filter]. The
  constants stand for no filtering at all and for the five filters a PNG row can have: none, left,
  above, average, Paeth.

## How the probes get inputs and record

- Images are made in the probe, as `CGImage` from a byte array through a data provider, in sRGB, 8
  bits per component unless the point asks for another layout. Use 48 by 32 pixels, four quadrants of
  different colors with unequal red, green and blue, as in `ImageIO/ImageSource`. Samples lie at least 4
  pixels from any color edge.
- The output is read back with `CGImageSource` from the written data. Every read-back records the
  type, count, container dictionary and each image's dictionary whole, recursively, under the key
  strings the dictionary holds.
- The size in bytes depends on the compressor and no documented rule gives it. Leave the value of
  `FileSize` out of the recorded dictionary and record only whether it equals the length of the
  data. Never record the encoded bytes or their number.
- PNG pixels are recorded as integers: the provider's bytes of one pixel per quadrant, and the bytes
  of the same pixels after drawing into an RGBA 8-bit `premultipliedLast` sRGB context. They are
  compared exactly.
- JPEG pixels are recorded with `.sample`, whose tolerance is 2/255 per component (PROMPT.md §7.3),
  after drawing into the same context. Provider bytes of a JPEG are not recorded as integers.
- Give the quality explicitly wherever JPEG pixels are recorded, except in the point on the default.
- Facts that the source does not report (row filters, chunks, JPEG markers) are read by a small parser
  in the probe that uses only the published PNG and JPEG formats.
- The text of a type ID is never recorded, only whether it is equal or different. Nothing a function
  logs is recorded.
- A file is written in the probe's temporary directory under a name of its own; its path is not
  recorded.
- Calls that may end the process (U12, U14, U15) stand alone in a probe each. Of a process that ended
  record only that, and the precondition.

## Unspecified: confirm with a probe

Names and values
- U1. The string each of the eight keys holds, and the number each of the six filter constants has.
  No rule generates them, so the domain must be recorded whole, one entry per constant.
- U2. The array of supported types: recorded whole, in order and sorted, because no rule generates
  it; separately whether it has `public.png` and `public.jpeg`, whether an identifier occurs twice,
  whether two calls agree, and which of its members the source's list lacks.
- U3. What `String(reflecting:)` gives for the types `CGImageDestination` and `CFMutableData`.
- U4. Whether two destinations on the same data are equal, and whether one is equal to itself with
  the same hash. Whether `CFGetTypeID` of a destination equals `CGImageDestinationGetTypeID()` and
  differs from `CGImageSourceGetTypeID()`.

Creation
- U5. Nil or a destination for each type: PNG, JPEG, an unknown string, the empty string, `png`,
  `PUBLIC.PNG`, `public.image`, and `org.webmproject.webp`, which the source reads.
- U6. Nil or a destination for each count: 0, 1, 2, -1, for PNG and for JPEG. Where count 0 gives a
  destination, what finalizing it with no image and with one image gives.
- U7. Options that mean nothing: an empty dictionary, an unknown key. Same read-back as nil or not.
- U8. Data that is not empty at creation: whether the old bytes are kept before the image, replaced,
  or make creation fail; and whether they change at creation, at adding, or only at finalizing. Record
  the length as zero, unchanged or other at each step.
- U9. A URL: a file that does not exist, one that does (replaced or not, by the old first bytes), a
  directory that does not exist, and a URL that is not a file URL. For each: nil or not, what
  finalizing returns, and whether a file exists after creation, after adding and after finalizing.

Adding and finalizing
- U10. One image, PNG and JPEG, with nil properties: what finalizing returns, type, count, both
  statuses, dictionaries and pixels. This settles which properties are written without being asked
  for: resolution, orientation, color profile, Exif dimensions, interlacing.
- U11. Finalizing with no image added, and with one added where two were declared: true or false,
  length zero or not, and what can be read back.
- U12. Adding two images where one was declared: what finalizing returns, the count, and which of the
  two colors image 0 has.
- U13. Two and three images, declared and added, of equal size: for PNG whether all can be read back
  in order, and with which frame dictionaries when no delay was given. For JPEG whether finalizing
  succeeds and which image is in the file. For PNG also a second image smaller, and one larger, than
  the first: result, sizes and pixels.
- U14. Finalizing twice: the second result, and whether the data is the same after it.
- U15. Adding an image, and setting properties, after finalizing: whether the data changes, and what a
  further finalizing returns.
- U16. From a source: index -1 and the count. What finalizing then returns and whether the output is
  readable.
- U17. From a source of the same and of the other format (the four pairs of PNG and JPEG): dictionaries
  and pixels. From JPEG to JPEG without options, whether the pixels are equal to the source's own
  decoded pixels, recorded as one Boolean, which tells copying from encoding again. The same with a
  quality of 0.1.
- U18. Inheritance from a source with a TIFF or Exif orientation of 6, a resolution and a PNG title:
  each inherited with nil properties, changed by a dictionary with another value, removed by
  `kCFNull` (write it as `NSNull()`). Whether changing one key of a nested dictionary keeps its other
  keys.
- U19. Whether the destination takes the pixels when the image is added or at finalizing: an image
  added, its bitmap context then drawn over, then finalized. Record the color read back.

Properties
- U20. Orientation, 1 to 8, by `kCGImagePropertyOrientation` and by `kCGImageDestinationOrientation`,
  in PNG and JPEG: which is read back, at top level and in the TIFF dictionary; the pixel size and the
  quadrant order, which tell a written tag from turned pixels. Values 0 and 9. Both keys at once with
  different values.
- U21. `kCGImagePropertyDPIWidth` and `...Height`: 72, 144 and 300 by 150 in both formats, the numbers
  read back, and the format dictionaries with them. One of the two alone.
- U22. The PNG dictionary: title, description, author, copyright, software, comment, creation and
  modification time with ASCII and with other text; gamma, chromaticities, sRGB intent; interlace
  type 1; pixels per meter. Which are read back, with what value and type. Interlacing also by the
  header byte of the file.
- U23. The JFIF dictionary in a JPEG: density, unit, progressive. Whether progressive gives a
  progressive frame marker.
- U24. The TIFF and Exif keys that have entries, in JPEG and PNG: read back or not. Exif dimensions
  that contradict the image: kept or corrected.
- U25. Facts a property cannot change: pixel width, height, depth, color model, alpha given with wrong
  values. Whether the result is that of nil properties.
- U26. Values of a wrong type (a string for the resolution, a number for the PNG dictionary) and
  unknown keys: what finalizing returns and which dictionary is read back.
- U27. Animation: loop count 0, 1 and 3 in the PNG dictionary set on the destination, delays of 0.02,
  0.1 and 0.5 with the frames. Loop count, both delays and frame info read back. The loop count given
  with a frame, and the delay given on the destination only. The unclamped key in place of the other.
- U28. Setting properties before and after adding images. The same key with different values on the
  destination and on the image: which wins, for orientation and for quality. Two calls with different
  keys: joined or replaced. Nil after a dictionary. Whether the dictionary reaches the second image.

Options
- U29. Quality of JPEG: 0, 0.5, 1, none, -1 and 2. Record flat colors with `.sample`, and whether the
  data for 0 is shorter than for 0.5 and that shorter than for 1, on an image with a gradient or
  noise. Whether none gives the same data as any of the given numbers, and whether -1 and 2 give the
  same as 0, 1 or none. Quality with PNG: pixels unchanged or not.
- U30. JPEG of an image with alpha: opaque, half and fully transparent quadrants, without a background
  (documented as white), with a background of unequal red, green and blue, with one that has an alpha
  component, with a gray one. Samples tell blending from dropping the alpha. The background key with
  PNG: alpha kept or not.
- U31. Maximum pixel size of 24, 7, 1, 48, 100, 0 and -1 on 48 by 32, and 24 on 32 by 48: size read
  back, with the rounding of the short side, and flat colors. Whether the size rule is that of the
  thumbnail in `ImageIO/ImageSource` (`thumbnail_limit_*`).
- U32. Embedded thumbnail in a JPEG of 640 by 480: whether the written file has a second JPEG inside
  its Exif data (by the parser), and that size. False and absent. The key with PNG.
- U33. Color for sharing with a Display P3 image and with an sRGB image, true and false, PNG and JPEG:
  the profile name read back and the samples drawn into sRGB.
- U34. Date and time: an Exif string, an ISO 8601 string with and without a zone, and other text, in
  JPEG and PNG: which keys appear and with what value.
- U35. PNG filter: each of the six constants, two of them joined, 0 and absent, in the PNG dictionary
  and at top level. The set of filter types of the rows, which the parser gets after inflating the
  pixel data. If inflating in the probe is not practical, record the pixels and whether the data
  differs from that written without the key. Pixels are unchanged in each case.

Layouts
- U36. Each layout as PNG and as JPEG: RGB without alpha, `premultipliedLast`, `premultipliedFirst`
  with 32-bit little order, straight `last`, `noneSkipLast`, gray 8, gray with alpha, 16-bit RGB,
  Display P3, CMYK, and an image mask. Record what finalizing returns, depth, color model, alpha and
  profile read back, and pixels. Half-transparent pixels in PNG are recorded as bytes: the premultiplied
  input is stored straight, and the rounding there and back is what the record must settle.
- U37. JPEG of flat colors at quality 1, read back within 2/255 of the input or not: black, white, the
  three primaries and the quadrant colors. Sizes that are no multiple of 8 or 16: 1 by 1, 17 by 9.

## Not probed

- Encoded size and bytes, time and memory. No page states them, and they change with the compressor.
- Other formats of the supported list, HEIC among them: one image each with its read-back.
- Images of thousands of pixels: one large flat image with its read-back.
- Use from several threads.
- Output that cannot be written for lack of space or rights: a destination on a read-only place in
  the sandbox.

## Holdout coverage

The holdout covers ordinary PNG and JPEG read-back, sequences and missing frames, empty
options and initially nonempty data, orientation (including conflicting keys), resolution,
maximum size, date, sharing color space, contradictory dimensions, destination properties,
quality, alpha background, small images, TIFF/Exif, context mutation, PNG animation, filters
and text, JPEG JFIF, and adding from a source. It uses different quadrant colors and image
sizes from the public observations where applicable. The oracle has yet to confirm these
observations.

## Follow-up observations to distinguish property handling

The first oracle observations for `*_property_orientation_*` and
`*_option_orientation_*` give the same read-back as nil properties. In contrast,
`png_to_png_nil`, `jpeg_tiff_exif` and `png_tiff_exif` report an orientation of 6
alongside resolution. The public orientation matrix with both DPI keys, and the
TIFF-only orientation probes without resolution, distinguish these conditions (U20).

For U28, the initial setter probes likewise have no distinguishing metadata in
read-back. The follow-up probes use both DPI keys and orientation, including
conflicting values, consecutive setter calls, clearing with nil, and propagation
to two PNG frames. The gradient JPEG probes compare data equality against separate
quality-only encodings to distinguish the conflicting options without recording
encoded bytes or lengths.

For U14 and U15, the first oracle results of both `*_finalize_twice` probes report
false for the second finalization and for data equality. The follow-up probes
record the relation of lengths, prefix preservation, and the complete read-back
after the second finalize, with and without an intervening add or setter call.

For U18, source-to-destination probes now record the input dictionary as well as
the resulting dictionary. They vary inherited resolution through top-level and
nested TIFF keys, including removal with null, and remove a single nested key
while leaving its neighbours unspecified. Both PNG and JPEG sources are covered.
