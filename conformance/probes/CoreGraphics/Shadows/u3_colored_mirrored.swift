// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Shadows_u3_colored_mirrored(_ r: Recorder) {
    let width = 64
    let height = 64
    var bytes = [UInt8](repeating: 0, count: width * height * 4)
    bytes.withUnsafeMutableBytes { buffer in
        do {
            let c = CGContext(data: buffer.baseAddress, width: width, height: height,
                              bitsPerComponent: 8, bytesPerRow: width * 4,
                              space: CGColorSpaceCreateDeviceRGB(),
                              bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            let ink = CGColor(colorSpace: CGColorSpaceCreateDeviceRGB(), components: [0, 0.2, 1, 0.6])!
            c.setFillColor(red: 1, green: 0.4, blue: 0, alpha: 1)
            c.translateBy(x: 0, y: 64)
            c.scaleBy(x: 1, y: -1)
            c.setShadow(offset: CGSize(width: 20, height: 16), blur: 0, color: ink)
            c.fill(CGRect(x: 8, y: 24, width: 12, height: 12))
        }
        let p14_34 = ((63 - 34) * width + 14) * 4
        r.record("14,34", (0..<4).map { Double(buffer[p14_34 + $0]) / 255 }, as: .sample)
        let p34_50 = ((63 - 50) * width + 34) * 4
        r.record("34,50", (0..<4).map { Double(buffer[p34_50 + $0]) / 255 }, as: .sample)
        let p34_18 = ((63 - 18) * width + 34) * 4
        r.record("34,18", (0..<4).map { Double(buffer[p34_18 + $0]) / 255 }, as: .sample)
        let p6_58 = ((63 - 58) * width + 6) * 4
        r.record("6,58", (0..<4).map { Double(buffer[p6_58 + $0]) / 255 }, as: .sample)
    }
}
