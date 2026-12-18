// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_EdgeCoverage_u6_rotated_translation_4(_ r: Recorder) {
    let size = 16
    var bytes = [UInt8](repeating: 0, count: size * size * 4)
    bytes.withUnsafeMutableBytes { buffer in
        do {
            let context = CGContext(data: buffer.baseAddress, width: size, height: size,
                                    bitsPerComponent: 8, bytesPerRow: size * 4,
                                    space: CGColorSpaceCreateDeviceRGB(),
                                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            context.setFillColor(red: 1, green: 0.4, blue: 0, alpha: 1)
            context.translateBy(x: 7.75 + 4.0 / 64, y: 8.25)
            context.rotate(by: CGFloat.pi / 6)
            context.fill(CGRect(x: -5, y: -3, width: 10, height: 6))
        }
        let pixels = (0..<size).map { row in
            (0..<size).map { column in
                let offset = (row * size + column) * 4
                return (0..<4).map { Double(buffer[offset + $0]) / 255 }
            }
        }
        r.record("pixels", pixels, as: .sample)
    }
}
