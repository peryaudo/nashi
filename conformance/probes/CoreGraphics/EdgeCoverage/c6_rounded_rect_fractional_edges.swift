// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_EdgeCoverage_c6_rounded_rect_fractional_edges(_ r: Recorder) {
    let width = 16
    let height = 16
    var bytes = [UInt8](repeating: 0, count: width * height * 4)
    bytes.withUnsafeMutableBytes { buffer in
        do {
            let context = CGContext(data: buffer.baseAddress, width: width, height: height,
                                    bitsPerComponent: 8, bytesPerRow: width * 4,
                                    space: CGColorSpaceCreateDeviceRGB(),
                                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            context.setFillColor(red: 1, green: 0.4, blue: 0, alpha: 1)
            context.addPath(CGPath(roundedRect: CGRect(x: 2.3, y: 3.7, width: 11.4, height: 9.1),
                                   cornerWidth: 3, cornerHeight: 3, transform: nil))
            context.fillPath()
        }
        let pixels = (0..<height).map { row in
            (0..<width).map { column in
                let offset = (row * width + column) * 4
                return (0..<4).map { Double(buffer[offset + $0]) / 255 }
            }
        }
        r.record("pixels", pixels, as: .sample)
    }
}
