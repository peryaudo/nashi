// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Shadows_u15_rect(_ r: Recorder) {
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
            c.setStrokeColor(red: 1, green: 0.4, blue: 0, alpha: 1)
            c.setLineWidth(6)
            c.setShadow(offset: CGSize(width: 24, height: 20), blur: 0, color: ink)
            c.stroke(CGRect(x: 10, y: 10, width: 24, height: 24))
        }
        let p16_10 = ((63 - 10) * width + 16) * 4
        r.record("16,10", (0..<4).map { Double(buffer[p16_10 + $0]) / 255 }, as: .sample)
        let p40_30 = ((63 - 30) * width + 40) * 4
        r.record("40,30", (0..<4).map { Double(buffer[p40_30 + $0]) / 255 }, as: .sample)
        let p46_42 = ((63 - 42) * width + 46) * 4
        r.record("46,42", (0..<4).map { Double(buffer[p46_42 + $0]) / 255 }, as: .sample)
        let p6_58 = ((63 - 58) * width + 6) * 4
        r.record("6,58", (0..<4).map { Double(buffer[p6_58 + $0]) / 255 }, as: .sample)
    }
}
