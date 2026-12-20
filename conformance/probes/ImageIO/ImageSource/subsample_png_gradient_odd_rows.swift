// SPDX-License-Identifier: Apache-2.0
// Pillow PNG, 33 x 25, gradient RGB fixture; JPEG quality 100, 4:4:4. Row records exclude stride padding.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_subsample_png_gradient_odd_rows(_ r: Recorder) {
    let data = Data(base64Encoded: "iVBORw0KGgoAAAANSUhEUgAAACEAAAAZCAIAAAAwr9D4AAAAgklEQVR4nNWVsQrAIAwFrxCp6P//b4dAKTS6mCe4ZMlwXMyLF3BjlVKHdbVlNIMCo5rQMroWwNQjjT3yyJQzuhYAxWhagM9KC/BZaQE+Ky3g9RACwjdXZDDY3SMzGNyS5On9PfKfZ08Gmxbw9RBusHsIAZPdPS+D8S3JlNvzD+oz+ACvbBEIWF3kdAAAAABJRU5ErkJggg==")!
    for factor in [1, 2, 3, 4, 8, 16] {
        let label = "factor_\(factor)"
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let image = CGImageSourceCreateImageAtIndex(source, 0, [kCGImageSourceSubsampleFactor: factor] as CFDictionary) else {
            r.record(label, nil)
            continue
        }
        r.record(label + "_layout", [image.width, image.height, image.bitsPerComponent, image.bitsPerPixel, image.bytesPerRow, Int(image.alphaInfo.rawValue), Int(image.bitmapInfo.rawValue)])
        guard let data = image.dataProvider?.data else { r.record(label + "_rows", nil); continue }
        let bytes = Array(data as Data)
        let rowLength = (image.width * image.bitsPerPixel + 7) / 8
        guard rowLength <= image.bytesPerRow, bytes.count >= image.bytesPerRow * (image.height - 1) + rowLength else {
            r.record(label + "_rows", nil)
            continue
        }
        r.record(label + "_rows", (0..<image.height).map { y in
            let start = y * image.bytesPerRow
            return Array(bytes[start..<(start + rowLength)])
        })
    }
}
