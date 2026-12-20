// SPDX-License-Identifier: Apache-2.0
// Pillow on Linux, 48 x 32, 16-bit gray samples 12345 and 32768 or four flat RGB palette quadrants with transparent index 0.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_decode_png_sixteen_gray_provider(_ r: Recorder) {
    let data = Data(base64Encoded: "iVBORw0KGgoAAAANSUhEUgAAADAAAAAgEAAAAAAhL3iDAAAAOElEQVR4nGM0sGQgCQQcJ009E2nKSQejFoxaMGrBqAWjFlADMDbQ2IKhH0SjFoxaMGrBqAUjwgIAjAoCPyjhvFEAAAAASUVORK5CYII=")!
    guard let source = CGImageSourceCreateWithData(data as CFData, nil) else {
        r.record("created", false)
        return
    }
    r.record("created", true)
    func observe(_ image: CGImage?, _ label: String) {
        guard let image else { r.record(label, nil); return }
        let w = image.width
        let h = image.height
        r.record(label + "_layout", [w, h, image.bitsPerComponent, image.bitsPerPixel, image.bytesPerRow, Int(image.alphaInfo.rawValue), Int(image.bitmapInfo.rawValue)])
        r.record(label + "_space", image.colorSpace.flatMap { $0.name }.map { String(describing: $0) })
        r.record(label + "_model", image.colorSpace?.model.rawValue)
        let points = [(w/4, h/4), (3*w/4, h/4), (w/4, 3*h/4), (3*w/4, 3*h/4)]
        if let data = image.dataProvider?.data {
            let bytes = Array(data as Data)
            var samples: [[UInt8]] = []
            for (x, y) in points {
                let first = y * image.bytesPerRow + x * image.bitsPerPixel / 8
                let count = max(1, (image.bitsPerPixel + 7) / 8)
                if first >= 0 && first + count <= bytes.count {
                    samples.append(Array(bytes[first..<(first + count)]))
                }
            }
            r.record(label + "_provider", samples)
        }
    }
    observe(CGImageSourceCreateImageAtIndex(source, 0, nil), "image")
}
