// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Shadows_opal_garden_record(_ r: Recorder) {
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
            c.setFillColor(red: 1, green: 0.4, blue: 0, alpha: 0.7)
            c.setStrokeColor(red: 0, green: 0.6, blue: 0.2, alpha: 0.7)
            c.setLineWidth(8)
            c.setShadow(offset: CGSize(width: 12, height: 0), blur: 0, color: ink)
            c.addRect(CGRect(x: 12, y: 12, width: 24, height: 24))
            c.drawPath(using: .fillStroke)
        }
        let p24_24 = ((63 - 24) * width + 24) * 4
        r.record("24,24", (0..<4).map { Double(buffer[p24_24 + $0]) / 255 }, as: .sample)
        let p46_24 = ((63 - 24) * width + 46) * 4
        r.record("46,24", (0..<4).map { Double(buffer[p46_24 + $0]) / 255 }, as: .sample)
        let p6_58 = ((63 - 58) * width + 6) * 4
        r.record("6,58", (0..<4).map { Double(buffer[p6_58 + $0]) / 255 }, as: .sample)
    }
}
