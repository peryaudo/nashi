// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Shadows_u3_colored_rotated(_ r: Recorder) {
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
            c.translateBy(x: 40, y: 8)
            c.rotate(by: .pi / 2)
            c.setShadow(offset: CGSize(width: 18, height: 4), blur: 0, color: ink)
            c.fill(CGRect(x: 4, y: 4, width: 12, height: 12))
        }
        let p30_18 = ((63 - 18) * width + 30) * 4
        r.record("30,18", (0..<4).map { Double(buffer[p30_18 + $0]) / 255 }, as: .sample)
        let p48_22 = ((63 - 22) * width + 48) * 4
        r.record("48,22", (0..<4).map { Double(buffer[p48_22 + $0]) / 255 }, as: .sample)
        let p26_36 = ((63 - 36) * width + 26) * 4
        r.record("26,36", (0..<4).map { Double(buffer[p26_36 + $0]) / 255 }, as: .sample)
        let p6_58 = ((63 - 58) * width + 6) * 4
        r.record("6,58", (0..<4).map { Double(buffer[p6_58 + $0]) / 255 }, as: .sample)
    }
}
