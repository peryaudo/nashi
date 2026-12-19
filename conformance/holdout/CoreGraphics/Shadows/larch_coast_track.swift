// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Shadows_larch_coast_track(_ r: Recorder) {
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
            source.setFillColor(red: 1, green: 0.4, blue: 0, alpha: 0.7)
            source.fill(CGRect(x: 0, y: 0, width: 16, height: 16))
            let image = source.makeImage()!
            c.interpolationQuality = .none
            c.setShadow(offset: CGSize(width: 8, height: 8), blur: 0, color: ink)
            c.draw(image, in: CGRect(x: 16, y: 16, width: 16, height: 16))
        }
        let p20_20 = ((63 - 20) * width + 20) * 4
        r.record("20,20", (0..<4).map { Double(buffer[p20_20 + $0]) / 255 }, as: .sample)
        let p28_28 = ((63 - 28) * width + 28) * 4
        r.record("28,28", (0..<4).map { Double(buffer[p28_28 + $0]) / 255 }, as: .sample)
        let p36_36 = ((63 - 36) * width + 36) * 4
        r.record("36,36", (0..<4).map { Double(buffer[p36_36 + $0]) / 255 }, as: .sample)
        let p6_58 = ((63 - 58) * width + 6) * 4
        r.record("6,58", (0..<4).map { Double(buffer[p6_58 + $0]) / 255 }, as: .sample)
    }
}
