// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Shadows_u27_prior_negative_infinite_blur(_ r: Recorder) {
    let width = 64
    let height = 64
    var bytes = [UInt8](repeating: 0, count: width * height * 4)
    bytes.withUnsafeMutableBytes { buffer in
        do {
            let c = CGContext(data: buffer.baseAddress, width: width, height: height,
                              bitsPerComponent: 8, bytesPerRow: width * 4,
                              space: CGColorSpaceCreateDeviceRGB(),
                              bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            c.setFillColor(red: 1, green: 0.4, blue: 0, alpha: 1)
            c.setShadow(offset: CGSize(width: 24, height: 16), blur: 0, color: CGColor(colorSpace: CGColorSpaceCreateDeviceRGB(), components: [0, 0, 0, 1])!)
            c.setShadow(offset: CGSize(width: 16, height: 24), blur: -CGFloat.infinity, color: CGColor(colorSpace: CGColorSpaceCreateDeviceRGB(), components: [0, 0.2, 1, 0.6])!)
            c.fill(CGRect(x: 12, y: 12, width: 12, height: 12))
        }
        let rows = (0...63).map { y in
            (0...63).map { x in
                let index = ((height - 1 - y) * width + x) * 4
                return (0..<4).map { Double(buffer[index + $0]) / 255 }
            }
        }
        r.record("rows", rows, as: .sample)
    }
}
