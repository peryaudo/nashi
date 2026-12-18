// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_EdgeCoverage_copper_moon_overlay(_ r: Recorder) {
    let size = 16
    var bytes = [UInt8](repeating: 0, count: size * size * 4)
    bytes.withUnsafeMutableBytes { buffer in
        do {
            let context = CGContext(data: buffer.baseAddress, width: size, height: size,
                                    bitsPerComponent: 8, bytesPerRow: size * 4,
                                    space: CGColorSpaceCreateDeviceRGB(),
                                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            context.setFillColor(red: 0, green: 0.2, blue: 1, alpha: 1)
            context.fill(CGRect(x: 1.75, y: 3.25, width: 8.5, height: 8.5))
            context.setFillColor(red: 1, green: 0.4, blue: 0, alpha: 0.5)
            context.fillEllipse(in: CGRect(x: 4.875, y: 5.125, width: 9.5, height: 9.5))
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
