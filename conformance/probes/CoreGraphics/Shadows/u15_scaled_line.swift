// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Shadows_u15_scaled_line(_ r: Recorder) {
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
            c.scaleBy(x: 2, y: 2)
            c.setStrokeColor(red: 1, green: 0.4, blue: 0, alpha: 1)
            c.setLineWidth(6)
            c.setLineWidth(3)
            c.setShadow(offset: CGSize(width: 10, height: 14), blur: 0, color: ink)
            c.move(to: CGPoint(x: 4, y: 8))
            c.addLine(to: CGPoint(x: 12, y: 8))
            c.strokePath()
        }
        let p16_16 = ((63 - 16) * width + 16) * 4
        r.record("16,16", (0..<4).map { Double(buffer[p16_16 + $0]) / 255 }, as: .sample)
        let p26_30 = ((63 - 30) * width + 26) * 4
        r.record("26,30", (0..<4).map { Double(buffer[p26_30 + $0]) / 255 }, as: .sample)
        let p36_44 = ((63 - 44) * width + 36) * 4
        r.record("36,44", (0..<4).map { Double(buffer[p36_44 + $0]) / 255 }, as: .sample)
        let p6_58 = ((63 - 58) * width + 6) * 4
        r.record("6,58", (0..<4).map { Double(buffer[p6_58 + $0]) / 255 }, as: .sample)
    }
}
