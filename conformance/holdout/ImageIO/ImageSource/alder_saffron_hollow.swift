// SPDX-License-Identifier: Apache-2.0
// Baseline grayscale JPEG, 64 x 64, unit quantization table.
// 64 blocks in raster order: block 0 has DC 3 only, block n has DC 3
// and exactly one AC coefficient 15 at zigzag position n (1...63).
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_alder_saffron_hollow(_ r: Recorder) {
    let data = Data(base64Encoded: "/9j/2wBDAAEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQH/wAALCABAAEABAREA/8QA0gAAAAAMAAAAAAAAAAAAAAAAAAECAwQFBgcICQoLEAAAAAAAAACiAAAAAAAAAAAA8AECAwQFBgcICQoREhMUFRYXGBkaISIjJCUmJygpKjEyMzQ1Njc4OTpBQkNERUZHSElKUVJTVFVWV1hZWmFiY2RlZmdoaWpxcnN0dXZ3eHl6gYKDhIWGh4iJipGSk5SVlpeYmZqhoqOkpaanqKmqsbKztLW2t7i5usHCw8TFxsfIycrR0tPU1dbX2Nna4eLj5OXm5+jp6vHy8/T19vf4+fr/2gAIAQEAAD8ALAABfAAD/AAGfAAI/AALfAAN/AAQfAAS/AAVfAAX/AAafAAc/AAffAAh/AAkfAAm/AAAQXwAAEP8AABGfAAASPwAAEt8AABN/AAAUHwAAFL8AABVfAAAV/wAAFp8AABc/AAAX3wAAGH8AABkfAAAZvwAAEBBfAAAQEP8AABARnwAAEBI/AAAQEt8AABATfwAAEBQfAAAQFL8AABAVXwAAEBX/AAAQFp8AABAXPwAAEBffAAAQGH8AABAZHwAAEBm/AAAQEBBfAAAQEBD/AAAQEBGfAAAQEBI/AAAQEBLfAAAQEBN/AAAQEBQfAAAQEBS/AAAQEBVfAAAQEBX/AAAQEBafAAAQEBc/AAAQEBffAAAQEBh/AAAQEBkf//Z")!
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
