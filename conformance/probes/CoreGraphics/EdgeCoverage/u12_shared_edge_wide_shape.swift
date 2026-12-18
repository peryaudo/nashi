// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_EdgeCoverage_u12_shared_edge_wide_shape(_ r: Recorder) {
    let size = 16
    var bytes = [UInt8](repeating: 0, count: size * size * 4)
    bytes.withUnsafeMutableBytes { buffer in
        do {
            let context = CGContext(data: buffer.baseAddress, width: size, height: size,
                                    bitsPerComponent: 8, bytesPerRow: size * 4,
                                    space: CGColorSpaceCreateDeviceRGB(),
                                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            context.addPath(CGPath(roundedRect: CGRect(x: 2.625, y: 2, width: 11, height: 12),
                                          cornerWidth: 4, cornerHeight: 4, transform: nil))
            context.clip()
            context.setFillColor(red: 1, green: 0.4, blue: 0, alpha: 1)
            context.fill(CGRect(x: 2.25, y: 4.25, width: 8.25, height: 7.5))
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
