// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Shadows_quartz_cavern_track(_ r: Recorder) {
    let width = 64
    let height = 64
    var bytes = [UInt8](repeating: 0, count: width * height * 4)
    bytes.withUnsafeMutableBytes { buffer in
        do {
            let c = CGContext(data: buffer.baseAddress, width: width, height: height,
                              bitsPerComponent: 8, bytesPerRow: width * 4,
                              space: CGColorSpaceCreateDeviceRGB(),
                              bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            let ink = CGColor(colorSpace: CGColorSpaceCreateDeviceRGB(), components: [0, 0.5, 1, 0.6])!
            c.setFillColor(red: 1, green: 0.4, blue: 0, alpha: 1)
            c.setShadow(offset: CGSize(width: 16, height: 0), blur: 0, color: ink)
            c.addRect(CGRect(x: 8, y: 8, width: 36, height: 36))
            c.addRect(CGRect(x: 18, y: 18, width: 16, height: 16))
            c.drawPath(using: .eoFill)
        }
        let p26_26 = ((63 - 26) * width + 26) * 4
        r.record("26,26", (0..<4).map { Double(buffer[p26_26 + $0]) / 255 }, as: .sample)
        let p47_26 = ((63 - 26) * width + 47) * 4
        r.record("47,26", (0..<4).map { Double(buffer[p47_26 + $0]) / 255 }, as: .sample)
        let p56_26 = ((63 - 26) * width + 56) * 4
        r.record("56,26", (0..<4).map { Double(buffer[p56_26 + $0]) / 255 }, as: .sample)
        let p6_58 = ((63 - 58) * width + 6) * 4
        r.record("6,58", (0..<4).map { Double(buffer[p6_58 + $0]) / 255 }, as: .sample)
    }
}
