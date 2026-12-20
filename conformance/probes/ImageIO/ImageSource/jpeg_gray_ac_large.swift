// SPDX-License-Identifier: Apache-2.0
// Baseline grayscale JPEG, 64 x 64, unit quantization table.
// 64 blocks in raster order: block 0 has DC -4 only, block n has DC -4
// and exactly one AC coefficient -127 at zigzag position n (1...63).
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_jpeg_gray_ac_large(_ r: Recorder) {
    let data = Data(base64Encoded: "/9j/2wBDAAEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQH/wAALCABAAEABAREA/8QA0gAAAAAMAAAAAAAAAAAAAAAAAAECAwQFBgcICQoLEAAAAAAAAACiAAAAAAAAAAAA8AECAwQFBgcICQoREhMUFRYXGBkaISIjJCUmJygpKjEyMzQ1Njc4OTpBQkNERUZHSElKUVJTVFVWV1hZWmFiY2RlZmdoaWpxcnN0dXZ3eHl6gYKDhIWGh4iJipGSk5SVlpeYmZqhoqOkpaanqKmqsbKztLW2t7i5usHCw8TFxsfIycrR0tPU1dbX2Nna4eLj5OXm5+jp6vHy8/T19vf4+fr/2gAIAQEAAD8ANgABAAAASAAADgAAAmAAAGAAAA6AAAIgAABOAAALAAABiAAANgAAB2AAAQAAACKAAASgAACeAAAAIQAAAARIAAAAjgAAABJgAAACYAAAAE6AAAAKIAAAAU4AAAArAAAABYgAAAC2AAAAF2AAAAMAAAAAYoAAAAygAAABngAAACAhAAAABARIAAAAgI4AAAAQEmAAAAICYAAAAEBOgAAACAogAAABAU4AAAAgKwAAAAQFiAAAAIC2AAAAEBdgAAACAwAAAABAYoAAAAgMoAAAAQGeAAAAICAhAAAABAQESAAAAICAjgAAABAQEmAAAAICAmAAAABAQE6AAAAICAogAAABAQFOAAAAICArAAAABAQFiAAAAICAtgAAABAQF2AAAAICAwAAAABAQGKAAAAICAygD//Z")!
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
