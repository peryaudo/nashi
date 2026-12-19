// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Shadows_u19_inside_shadow(_ r: Recorder) {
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
            c.setShadow(offset: CGSize(width: 12, height: 0), blur: 0, color: ink)
            c.beginTransparencyLayer(auxiliaryInfo: nil)
            c.setShadow(offset: CGSize(width: 0, height: 20), blur: 0, color: ink)
            c.fill(CGRect(x: 18, y: 18, width: 20, height: 20))
            c.fill(CGRect(x: 8, y: 8, width: 20, height: 20))
            c.endTransparencyLayer()
        }
        let p14_14 = ((63 - 14) * width + 14) * 4
        r.record("14,14", (0..<4).map { Double(buffer[p14_14 + $0]) / 255 }, as: .sample)
        let p34_23 = ((63 - 23) * width + 34) * 4
        r.record("34,23", (0..<4).map { Double(buffer[p34_23 + $0]) / 255 }, as: .sample)
        let p46_24 = ((63 - 24) * width + 46) * 4
        r.record("46,24", (0..<4).map { Double(buffer[p46_24 + $0]) / 255 }, as: .sample)
        let p6_58 = ((63 - 58) * width + 6) * 4
        r.record("6,58", (0..<4).map { Double(buffer[p6_58 + $0]) / 255 }, as: .sample)
        let p24_48 = ((63 - 48) * width + 24) * 4
        r.record("24,48", (0..<4).map { Double(buffer[p24_48 + $0]) / 255 }, as: .sample)
        let p46_48 = ((63 - 48) * width + 46) * 4
        r.record("46,48", (0..<4).map { Double(buffer[p46_48 + $0]) / 255 }, as: .sample)
    }
}
