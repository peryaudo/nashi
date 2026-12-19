// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Shadows_sequoia_vista_record(_ r: Recorder) {
    let width = 96
    let height = 64
    var bytes = [UInt8](repeating: 0, count: width * height * 4)
    bytes.withUnsafeMutableBytes { buffer in
        do {
            let c = CGContext(data: buffer.baseAddress, width: width, height: height,
                              bitsPerComponent: 8, bytesPerRow: width * 4,
                              space: CGColorSpaceCreateDeviceRGB(),
                              bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            c.setFillColor(red: 1, green: 0.4, blue: 0, alpha: 0.75)
            c.setShadow(offset: CGSize(width: 48, height: 0), blur: 2.5, color: CGColor(colorSpace: CGColorSpaceCreateDeviceRGB(), components: [0, 0, 0, 0.6])!)
            c.setAlpha(0.75)
            c.fill(CGRect(x: 8, y: 32, width: 1, height: 1))
        }
        let rows = (16...48).map { y in
            (40...72).map { x in
                let index = ((height - 1 - y) * width + x) * 4
                return Double(buffer[index + 3]) / 255
            }
        }
        r.record("rows", rows, as: .sample)
        r.record("outside", (0..<4).map { Double(buffer[$0]) / 255 }, as: .sample)
    }
}
