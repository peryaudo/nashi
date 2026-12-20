// SPDX-License-Identifier: Apache-2.0
// Pillow PNG, 32 x 24, gradient RGB fixture; JPEG quality 100, 4:4:4. Row records exclude stride padding.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_subsample_png_gradient_even_rows(_ r: Recorder) {
    let data = Data(base64Encoded: "iVBORw0KGgoAAAANSUhEUgAAACAAAAAYCAIAAAAUMWhjAAAAm0lEQVR4nO2VSw6AIAxEn0mbQPT+53UhUYz8La7cTQo8knYYFsAhDnWoQ3wQsQ6rPqMLpzwqrAIKCqeIdbJY3XAVhXUiHeS4YBade4vs6XGLptCTM7CkP2dgTKfBpq/oyRZZ0ss2NaCTt6kNHVTYJtKrMzB4g71R0d3PrqgYmVZ7VAx6oTEqxp3WEhWvfPz/aNXiBz9aIios02kHRf4QgnpQkykAAAAASUVORK5CYII=")!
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
