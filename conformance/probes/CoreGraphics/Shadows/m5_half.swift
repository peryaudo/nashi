// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Shadows_m5_half(_ r: Recorder) {
    let width = 160
    let height = 64
    var bytes = [UInt8](repeating: 0, count: width * height * 4)
    bytes.withUnsafeMutableBytes { buffer in
        do {
            let c = CGContext(data: buffer.baseAddress, width: width, height: height,
                              bitsPerComponent: 8, bytesPerRow: width * 4,
                              space: CGColorSpaceCreateDeviceRGB(),
                              bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            c.setFillColor(red: 1, green: 0.4, blue: 0, alpha: 1)
            c.setFillColor(red: 1, green: 0.4, blue: 0, alpha: 0.5)
            c.setShadow(offset: CGSize(width: 72, height: 0), blur: 4, color: CGColor(colorSpace: CGColorSpaceCreateDeviceRGB(), components: [0, 0, 0, 1])!)
            c.fill(CGRect(x: 8, y: 8, width: 48, height: 48))
        }
        let rows = (32...32).map { y in
            (56...159).map { x in
                let index = ((63 - y) * width + x) * 4
                return (0..<4).map { Double(buffer[index + $0]) / 255 }
            }
        }
        r.record("rows", rows, as: .sample)
        r.record("outside", (0..<4).map { Double(buffer[$0]) / 255 }, as: .sample)
    }
}
