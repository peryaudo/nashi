<!-- SPDX-License-Identifier: Apache-2.0 -->
# tools/jpeg-flow

Says, for each key a probe records (`record` or `samples`), whether the value holds pixels read after decoding a JPEG and
nothing else. `tools/comparator` asks it (`tools/comparator/jpeg_flow.py`; its rule is in the
comparator's README, "Pixels of a JPEG"). It reads the source with swift-syntax (the toolchain's
own copy, ADR-0019).

    . harness/env.sh && swift build --product jpeg-flow && .build/debug/jpeg-flow <probe.swift>

A path that is not a regular file (a symbolic link, a directory, a FIFO), a file that is not UTF-8,
or one the parser reports syntax errors in stops the run with exit status 1 and one line on standard
error; a wrong command line exits 2. On success the answer is one JSON object on standard output,
exit status 0.

## Format, version 1

```
{"format": 1, "records": [{"key": [<part>...], "jpeg": <bool>, "empty": <bool>}...]}
```

One record for each key the probe's `record(_:_:)` and `samples(_:_:size:points:)` calls give, as far as the source tells: `key` is
its text in parts, a string, or `null` for a part the source does not fix. `jpeg` is true when every
value recorded under the key holds only pixels of a decoded JPEG; `empty` when every one holds no
value at all (`nil`, `[]`). The calls of one key are one record.

## What it follows

The tool runs the probe over where pixels come from in place of pixels: it takes every branch,
takes a loop twice and a function of the probe again for every call. A value is made of JPEG
pixels, other pixels and numbers that are no pixels, and a file (`Data`) knows its format and what
was written into it.

- A file is a JPEG when it is a `base64Encoded` literal that starts `/9j/`, a list of integer
  literals that starts 255, 216, 255, or what a destination of type `public.jpeg`,
  `jpegData(compressionQuality:)` or a renderer's `jpegData` wrote.
- Decoding a JPEG gives JPEG pixels. Decoding any other file gives the pixels it was written from, so
  a JPEG taken over into a PNG stays one and a PNG that was never a JPEG does not.
- Pixels are reached through `cgImage`, `dataProvider`, `data`, pointers, contexts the picture is
  drawn into, lists and closures. Any other property (a size, a stride, an alpha kind, an
  orientation, a color space) is a number of its own, and so is a file's own bytes.
- A drawing of the probe's own, a named or system image, a picture of unknown origin, or a pixel
  the probe writes are other pixels.

- A number the source writes out may scale or move a pixel. A size or a count beside a pixel, in one
  operation, call or list, is no pixel: so is what `reduce` gives, what a choice on a pixel picks,
  and a variable set again without a pixel.
- A type name called to make a value (`[UInt8](…)`) is no number. A buffer made of one number
  (`repeating:`) is there to be filled: its number is none of the pixels once it is, and is a number
  where nothing was written or beside other values.
- Memory is shared by the variable, the pointers to it and the contexts made on it. Copies
  (`copyBytes`, `copyMemory`, `initialize`, `update`, `memcpy`, `CFDataGetBytes`), subscript and
  `pointee` writes through any pointer, and drawing into any context on it go into that memory.
- `samples(_:_:size:points:)` records what its view shows. A `UIView`, `UIImageView` or `CALayer`
  the probe makes shows the pictures set as its `image` or `contents` and those of its subviews and
  sublayers; any other property but one that places them (a color, an alpha), any other method, and
  a view of another type are pixels of the probe's own.
- Assignments, `append` and its kin, `replaceSubrange`, and `inout` parameters of the probe's functions are followed.
  Any other method call may change the variable it is called on, and code not known may write
  into its `inout` and buffer arguments: what may be changed so is no JPEG pixel from then on.

What it does not understand it means to take as no JPEG pixel, so that a record is exact. Code in
a type the probe declares is not run, and its records are not seen.
