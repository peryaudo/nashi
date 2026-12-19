// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Shadows_heather_ravine_course(_ r: Recorder) {
    let width = 96
    let height = 64
    var bytes = [UInt8](repeating: 0, count: width * height * 4)
    bytes.withUnsafeMutableBytes { buffer in
        do {
            let c = CGContext(data: buffer.baseAddress, width: width, height: height,
                              bitsPerComponent: 8, bytesPerRow: width * 4,
                              space: CGColorSpaceCreateDeviceRGB(),
                              bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            c.setFillColor(red: 1, green: 0.4, blue: 0, alpha: 1)
            let source = CGContext(data: nil, width: 16, height: 16, bitsPerComponent: 8,
                                   bytesPerRow: 64, space: CGColorSpaceCreateDeviceRGB(),
                                   bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            source.clear(CGRect(x: 0, y: 0, width: 16, height: 16))
            source.setFillColor(red: 1, green: 0.4, blue: 0, alpha: 1)
            source.fill(CGRect(x: 0, y: 0, width: 16, height: 16))
            let image = source.makeImage()!
            c.interpolationQuality = .none
            c.setShadow(offset: CGSize(width: 48, height: 0), blur: 5, color: CGColor(colorSpace: CGColorSpaceCreateDeviceRGB(), components: [0, 0, 0, 1])!)
            c.draw(image, in: CGRect(x: 8, y: 24, width: 16, height: 16))
        }
        let rows = (32...32).map { y in
            (32...95).map { x in
                let index = ((63 - y) * width + x) * 4
                return Double(buffer[index + 3]) / 255
            }
        }
        r.record("rows", rows, as: .sample)
        r.record("outside", (0..<4).map { Double(buffer[$0]) / 255 }, as: .sample)
    }
}
