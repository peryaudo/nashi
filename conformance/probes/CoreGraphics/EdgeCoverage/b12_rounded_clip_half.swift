// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_EdgeCoverage_b12_rounded_clip_half(_ r: Recorder) {
    let size = 16
    var bytes = [UInt8](repeating: 0, count: size * size * 4)
    bytes.withUnsafeMutableBytes { buffer in
        do {
            let context = CGContext(data: buffer.baseAddress, width: size, height: size,
                                    bitsPerComponent: 8, bytesPerRow: size * 4,
                                    space: CGColorSpaceCreateDeviceRGB(),
                                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            context.addPath(CGPath(roundedRect: CGRect(x: 2, y: 2, width: 12, height: 12),
                                          cornerWidth: 5, cornerHeight: 5, transform: nil))
            context.clip()
            context.setFillColor(red: 1, green: 0.4, blue: 0, alpha: 0.5)
            context.fill(CGRect(x: 0, y: 0, width: 16, height: 16))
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
