// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Shadows_m11_fractional_negative_0_25_blur_4(_ r: Recorder) {
    let width = 96
    let height = 96
    var bytes = [UInt8](repeating: 0, count: width * height * 4)
    bytes.withUnsafeMutableBytes { buffer in
        do {
            let c = CGContext(data: buffer.baseAddress, width: width, height: height,
                              bitsPerComponent: 8, bytesPerRow: width * 4,
                              space: CGColorSpaceCreateDeviceRGB(),
                              bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            c.setFillColor(red: 1, green: 0.4, blue: 0, alpha: 1)
            c.setShadow(offset: CGSize(width: -28.25, height: -28.25), blur: 4, color: CGColor(colorSpace: CGColorSpaceCreateDeviceRGB(), components: [0, 0, 0, 1])!)
            c.fill(CGRect(x: 64, y: 64, width: 24, height: 24))
        }
        let row = (24...71).map { x in
            Double(buffer[((height - 1 - 48) * width + x) * 4 + 3]) / 255
        }
        r.record("row", row, as: .sample)
        let column = (24...71).map { y in
            Double(buffer[((height - 1 - y) * width + 48) * 4 + 3]) / 255
        }
        r.record("column", column, as: .sample)
        r.record("outside", (0..<4).map { Double(buffer[$0]) / 255 }, as: .sample)
    }
}
