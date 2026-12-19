// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Shadows_marble_river_course(_ r: Recorder) {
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
            c.setShadow(offset: CGSize(width: 23, height: 19), blur: 0, color: ink)
            c.move(to: CGPoint(x: 8, y: 12))
            c.addLine(to: CGPoint(x: 28, y: 12))
            c.strokePath()
        }
        let p18_12 = ((63 - 12) * width + 18) * 4
        r.record("18,12", (0..<4).map { Double(buffer[p18_12 + $0]) / 255 }, as: .sample)
        let p42_32 = ((63 - 32) * width + 42) * 4
        r.record("42,32", (0..<4).map { Double(buffer[p42_32 + $0]) / 255 }, as: .sample)
        let p6_58 = ((63 - 58) * width + 6) * 4
        r.record("6,58", (0..<4).map { Double(buffer[p6_58 + $0]) / 255 }, as: .sample)
    }
}
