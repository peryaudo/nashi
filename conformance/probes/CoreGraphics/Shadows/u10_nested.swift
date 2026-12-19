// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Shadows_u10_nested(_ r: Recorder) {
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
            c.setShadow(offset: CGSize(width: 24, height: 16), blur: 0, color: ink)
            c.saveGState()
            c.setShadow(offset: CGSize(width: -8, height: 30), blur: 0, color: ink)
            c.saveGState()
            c.setShadow(offset: CGSize(width: 30, height: -8), blur: 0, color: ink)
            c.restoreGState()
            c.fill(CGRect(x: 12, y: 12, width: 12, height: 12))
            c.restoreGState()
            c.fill(CGRect(x: 12, y: 40, width: 8, height: 8))
        }
        let p18_18 = ((63 - 18) * width + 18) * 4
        r.record("18,18", (0..<4).map { Double(buffer[p18_18 + $0]) / 255 }, as: .sample)
        let p10_48 = ((63 - 48) * width + 10) * 4
        r.record("10,48", (0..<4).map { Double(buffer[p10_48 + $0]) / 255 }, as: .sample)
        let p42_34 = ((63 - 34) * width + 42) * 4
        r.record("42,34", (0..<4).map { Double(buffer[p42_34 + $0]) / 255 }, as: .sample)
        let p16_44 = ((63 - 44) * width + 16) * 4
        r.record("16,44", (0..<4).map { Double(buffer[p16_44 + $0]) / 255 }, as: .sample)
        let p40_60 = ((63 - 60) * width + 40) * 4
        r.record("40,60", (0..<4).map { Double(buffer[p40_60 + $0]) / 255 }, as: .sample)
        let p60_6 = ((63 - 6) * width + 60) * 4
        r.record("60,6", (0..<4).map { Double(buffer[p60_6 + $0]) / 255 }, as: .sample)
    }
}
