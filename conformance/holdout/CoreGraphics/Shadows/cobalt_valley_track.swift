// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Shadows_cobalt_valley_track(_ r: Recorder) {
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
            c.setShadow(offset: CGSize(width: -23, height: -15), blur: 0, color: ink)
            c.fill(CGRect(x: 26, y: 26, width: 12, height: 12))
        }
        let p32_32 = ((63 - 32) * width + 32) * 4
        r.record("32,32", (0..<4).map { Double(buffer[p32_32 + $0]) / 255 }, as: .sample)
        let p56_48 = ((63 - 48) * width + 56) * 4
        r.record("56,48", (0..<4).map { Double(buffer[p56_48 + $0]) / 255 }, as: .sample)
        let p8_48 = ((63 - 48) * width + 8) * 4
        r.record("8,48", (0..<4).map { Double(buffer[p8_48 + $0]) / 255 }, as: .sample)
        let p56_16 = ((63 - 16) * width + 56) * 4
        r.record("56,16", (0..<4).map { Double(buffer[p56_16 + $0]) / 255 }, as: .sample)
        let p8_16 = ((63 - 16) * width + 8) * 4
        r.record("8,16", (0..<4).map { Double(buffer[p8_16 + $0]) / 255 }, as: .sample)
        let p6_60 = ((63 - 60) * width + 6) * 4
        r.record("6,60", (0..<4).map { Double(buffer[p6_60 + $0]) / 255 }, as: .sample)
    }
}
