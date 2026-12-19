// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Shadows_u17_scaled(_ r: Recorder) {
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
            c.scaleBy(x: 2, y: 2)
            c.setShadow(offset: CGSize(width: 10, height: 14), blur: 0, color: ink)
            c.draw(image, in: CGRect(x: 4, y: 4, width: 8, height: 8))
        }
        let p14_14 = ((63 - 14) * width + 14) * 4
        r.record("14,14", (0..<4).map { Double(buffer[p14_14 + $0]) / 255 }, as: .sample)
        let p22_28 = ((63 - 28) * width + 22) * 4
        r.record("22,28", (0..<4).map { Double(buffer[p22_28 + $0]) / 255 }, as: .sample)
        let p40_46 = ((63 - 46) * width + 40) * 4
        r.record("40,46", (0..<4).map { Double(buffer[p40_46 + $0]) / 255 }, as: .sample)
        let p6_58 = ((63 - 58) * width + 6) * 4
        r.record("6,58", (0..<4).map { Double(buffer[p6_58 + $0]) / 255 }, as: .sample)
    }
}
