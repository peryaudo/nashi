// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_EdgeCoverage_c2_long_thin_ellipse(_ r: Recorder) {
    let width = 128
    let height = 16
    var bytes = [UInt8](repeating: 0, count: width * height * 4)
    bytes.withUnsafeMutableBytes { buffer in
        do {
            let context = CGContext(data: buffer.baseAddress, width: width, height: height,
                                    bitsPerComponent: 8, bytesPerRow: width * 4,
                                    space: CGColorSpaceCreateDeviceRGB(),
                                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            context.setFillColor(red: 1, green: 0.4, blue: 0, alpha: 1)
            context.fillEllipse(in: CGRect(x: 2.5, y: 2.25, width: 120, height: 6))
        }
        let pixels = (0..<height).map { row in
            (0..<width).map { column in
                Double(buffer[(row * width + column) * 4 + 3]) / 255
            }
        }
        r.record("alpha", pixels, as: .sample)
    }
}
