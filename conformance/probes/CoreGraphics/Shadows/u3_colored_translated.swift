// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Shadows_u3_colored_translated(_ r: Recorder) {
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
            c.translateBy(x: 10, y: 6)
            c.setShadow(offset: CGSize(width: 24, height: 20), blur: 0, color: ink)
            c.fill(CGRect(x: 4, y: 4, width: 12, height: 12))
        }
        let p20_16 = ((63 - 16) * width + 20) * 4
        r.record("20,16", (0..<4).map { Double(buffer[p20_16 + $0]) / 255 }, as: .sample)
        let p44_36 = ((63 - 36) * width + 44) * 4
        r.record("44,36", (0..<4).map { Double(buffer[p44_36 + $0]) / 255 }, as: .sample)
        let p6_50 = ((63 - 50) * width + 6) * 4
        r.record("6,50", (0..<4).map { Double(buffer[p6_50 + $0]) / 255 }, as: .sample)
    }
}
