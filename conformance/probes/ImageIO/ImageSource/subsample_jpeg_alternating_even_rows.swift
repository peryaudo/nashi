// SPDX-License-Identifier: Apache-2.0
// Pillow JPEG, 32 x 24, alternating RGB fixture; JPEG quality 100, 4:4:4. Row records exclude stride padding.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_subsample_jpeg_alternating_even_rows(_ r: Recorder) {
    let data = Data(base64Encoded: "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")!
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
