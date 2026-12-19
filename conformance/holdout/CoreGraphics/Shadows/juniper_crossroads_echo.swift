// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Shadows_juniper_crossroads_echo(_ r: Recorder) {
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
            c.setStrokeColor(red: 1, green: 0.4, blue: 0, alpha: 0.7)
            c.setShadow(offset: CGSize(width: 24, height: 24), blur: 0, color: ink)
            c.move(to: CGPoint(x: 8, y: 16))
            c.addLine(to: CGPoint(x: 24, y: 16))
            c.move(to: CGPoint(x: 16, y: 8))
            c.addLine(to: CGPoint(x: 16, y: 24))
            c.strokePath()
        }
        let p40_40 = ((63 - 40) * width + 40) * 4
        r.record("40,40", (0..<4).map { Double(buffer[p40_40 + $0]) / 255 }, as: .sample)
        let p34_40 = ((63 - 40) * width + 34) * 4
        r.record("34,40", (0..<4).map { Double(buffer[p34_40 + $0]) / 255 }, as: .sample)
        let p6_58 = ((63 - 58) * width + 6) * 4
        r.record("6,58", (0..<4).map { Double(buffer[p6_58 + $0]) / 255 }, as: .sample)
    }
}
