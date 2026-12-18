// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_EdgeCoverage_persistent_switch_setting(_ r: Recorder) {
    let size = 8
    var bytes = [UInt8](repeating: 0, count: size * size * 4)
    bytes.withUnsafeMutableBytes { buffer in
        do {
            let context = CGContext(data: buffer.baseAddress, width: size, height: size,
                                    bitsPerComponent: 8, bytesPerRow: size * 4,
                                    space: CGColorSpaceCreateDeviceRGB(),
                                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            context.setFillColor(red: 1, green: 0.4, blue: 0, alpha: 1)
            context.saveGState()
            context.setAllowsAntialiasing(false)
            context.restoreGState()
            context.fill(CGRect(x: 2.375, y: 1.25, width: 3.875, height: 4))
        }
        let alpha = (0..<size).map { row in
            (0..<size).map { column in
                Double(buffer[(row * size + column) * 4 + 3]) / 255
            }
        }
        r.record("alpha", alpha, as: .sample)
    }
}
