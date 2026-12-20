// SPDX-License-Identifier: Apache-2.0
// Baseline grayscale JPEG, 64 x 64, unit quantization table.
// 64 blocks in raster order: block 0 has DC 4 only, block n has DC 4
// and exactly one AC coefficient 31 at zigzag position n (1...63).
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_jpeg_gray_ac_half_dc(_ r: Recorder) {
    let data = Data(base64Encoded: "/9j/2wBDAAEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQH/wAALCABAAEABAREA/8QA0gAAAAAMAAAAAAAAAAAAAAAAAAECAwQFBgcICQoLEAAAAAAAAACiAAAAAAAAAAAA8AECAwQFBgcICQoREhMUFRYXGBkaISIjJCUmJygpKjEyMzQ1Njc4OTpBQkNERUZHSElKUVJTVFVWV1hZWmFiY2RlZmdoaWpxcnN0dXZ3eHl6gYKDhIWGh4iJipGSk5SVlpeYmZqhoqOkpaanqKmqsbKztLW2t7i5usHCw8TFxsfIycrR0tPU1dbX2Nna4eLj5OXm5+jp6vHy8/T19vf4+fr/2gAIAQEAAD8AOAAA3wABD4AA18AAk+AAXfAAOPgAIXwAEz4ACt8ABg+AA1fAAdPgAP3wAIj4AEl8ACc+AAAg3wAAEQ+AAAjXwAAEk+AAAl3wAAE4+AAAoXwAAFM+AAAq3wAAFg+AAAtXwAAF0+AAAv3wAAGI+AAAyXwAAGc+AAAgIN8AABARD4AACAjXwAAEBJPgAAICXfAAAQE4+AAAgKF8AABAUz4AACAq3wAAEBYPgAAIC1fAAAQF0+AAAgL98AABAYj4AACAyXwAAEBnPgAAICAg3wAAEBARD4AACAgI18AABAQEk+AAAgICXfAAAQEBOPgAAICAoXwAAEBAUz4AACAgKt8AABAQFg+AAAgIC1fAAAQEBdPgAAICAv3wAAEBAYj4AACAgMl//9k=")!
    guard let source = CGImageSourceCreateWithData(data as CFData, nil),
          let image = CGImageSourceCreateImageAtIndex(source, 0, nil) else {
        r.record("image", nil)
        return
    }
    r.record("layout", [image.width, image.height, image.bitsPerComponent, image.bitsPerPixel, image.bytesPerRow])
    guard let data = image.dataProvider?.data else { r.record("rows", nil); return }
    let bytes = Array(data as Data)
    let rowLength = (image.width * image.bitsPerPixel + 7) / 8
    guard rowLength <= image.bytesPerRow, bytes.count >= image.bytesPerRow * (image.height - 1) + rowLength else {
        r.record("rows", nil)
        return
    }
    r.record("rows", (0..<image.height).map { y in
        let start = y * image.bytesPerRow
        return Array(bytes[start..<(start + rowLength)])
    })
}
