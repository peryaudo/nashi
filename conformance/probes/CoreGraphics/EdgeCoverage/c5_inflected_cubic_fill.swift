// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_EdgeCoverage_c5_inflected_cubic_fill(_ r: Recorder) {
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
            context.move(to: CGPoint(x: 1, y: 8))
            context.addCurve(to: CGPoint(x: 15, y: 8), control1: CGPoint(x: 5, y: 24),
                             control2: CGPoint(x: 11, y: -8))
            context.closePath()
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
