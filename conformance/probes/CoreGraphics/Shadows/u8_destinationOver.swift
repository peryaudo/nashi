// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Shadows_u8_destinationOver(_ r: Recorder) {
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
            c.setFillColor(red: 0.8, green: 0.6, blue: 0.2, alpha: 1)
            c.fill(CGRect(x: 0, y: 0, width: 64, height: 64))
            c.setFillColor(red: 1, green: 0.4, blue: 0, alpha: 1)
            c.setFillColor(red: 1, green: 0.4, blue: 0, alpha: 0.5)
            c.setShadow(offset: CGSize(width: 12, height: 12), blur: 0, color: ink)
            c.setBlendMode(.destinationOver)
            c.fill(CGRect(x: 16, y: 16, width: 24, height: 24))
        }
        let p22_22 = ((63 - 22) * width + 22) * 4
        r.record("22,22", (0..<4).map { Double(buffer[p22_22 + $0]) / 255 }, as: .sample)
        let p34_34 = ((63 - 34) * width + 34) * 4
        r.record("34,34", (0..<4).map { Double(buffer[p34_34 + $0]) / 255 }, as: .sample)
        let p46_46 = ((63 - 46) * width + 46) * 4
        r.record("46,46", (0..<4).map { Double(buffer[p46_46 + $0]) / 255 }, as: .sample)
        let p6_58 = ((63 - 58) * width + 6) * 4
        r.record("6,58", (0..<4).map { Double(buffer[p6_58 + $0]) / 255 }, as: .sample)
    }
}
