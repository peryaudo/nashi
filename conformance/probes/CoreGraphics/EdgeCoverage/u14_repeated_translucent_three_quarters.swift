// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_EdgeCoverage_u14_repeated_translucent_three_quarters(_ r: Recorder) {
    let size = 16
    var bytes = [UInt8](repeating: 0, count: size * size * 4)
    bytes.withUnsafeMutableBytes { buffer in
        do {
            let context = CGContext(data: buffer.baseAddress, width: size, height: size,
                                    bitsPerComponent: 8, bytesPerRow: size * 4,
                                    space: CGColorSpaceCreateDeviceRGB(),
                                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            context.setFillColor(red: 0, green: 0.2, blue: 1, alpha: 0.75)
            context.fillEllipse(in: CGRect(x: 2.5, y: 1.75, width: 11, height: 11))
            context.setFillColor(red: 1, green: 0.4, blue: 0, alpha: 0.75)
            context.fillEllipse(in: CGRect(x: 2.5, y: 1.75, width: 11, height: 11))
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
