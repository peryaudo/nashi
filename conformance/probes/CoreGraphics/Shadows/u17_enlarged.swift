// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Shadows_u17_enlarged(_ r: Recorder) {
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
            let source = CGContext(data: nil, width: 16, height: 16, bitsPerComponent: 8,
                                   bytesPerRow: 64, space: CGColorSpaceCreateDeviceRGB(),
                                   bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            source.clear(CGRect(x: 0, y: 0, width: 16, height: 16))
            source.setFillColor(red: 1, green: 0.4, blue: 0, alpha: 1)
            source.fill(CGRect(x: 0, y: 0, width: 16, height: 16))
            let image = source.makeImage()!
            c.interpolationQuality = .none
            c.setShadow(offset: CGSize(width: 24, height: 24), blur: 0, color: ink)
            c.draw(image, in: CGRect(x: 4, y: 4, width: 32, height: 32))
        }
        let p12_12 = ((63 - 12) * width + 12) * 4
        r.record("12,12", (0..<4).map { Double(buffer[p12_12 + $0]) / 255 }, as: .sample)
        let p30_30 = ((63 - 30) * width + 30) * 4
        r.record("30,30", (0..<4).map { Double(buffer[p30_30 + $0]) / 255 }, as: .sample)
        let p48_48 = ((63 - 48) * width + 48) * 4
        r.record("48,48", (0..<4).map { Double(buffer[p48_48 + $0]) / 255 }, as: .sample)
        let p6_58 = ((63 - 58) * width + 6) * 4
        r.record("6,58", (0..<4).map { Double(buffer[p6_58 + $0]) / 255 }, as: .sample)
    }
}
