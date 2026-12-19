// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Shadows_sycamore_ridge_journey(_ r: Recorder) {
    let width = 96
    let height = 64
    var bytes = [UInt8](repeating: 0, count: width * height * 4)
    bytes.withUnsafeMutableBytes { buffer in
        do {
            let c = CGContext(data: buffer.baseAddress, width: width, height: height,
                              bitsPerComponent: 8, bytesPerRow: width * 4,
                              space: CGColorSpaceCreateDeviceRGB(),
                              bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            let source = CGContext(data: nil, width: 2, height: 1, bitsPerComponent: 8,
                                   bytesPerRow: 8, space: CGColorSpaceCreateDeviceRGB(),
                                   bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            source.clear(CGRect(x: 0, y: 0, width: 2, height: 1))
            source.setFillColor(red: 1, green: 0.4, blue: 0, alpha: 1)
            source.fill(CGRect(x: 0, y: 0, width: 1, height: 1))
            source.setFillColor(red: 1, green: 0.4, blue: 0, alpha: 0.5)
            source.fill(CGRect(x: 1, y: 0, width: 1, height: 1))
            let image = source.makeImage()!
            c.interpolationQuality = .none
            c.setShadow(offset: CGSize(width: 48, height: 0), blur: 2.5, color: CGColor(colorSpace: CGColorSpaceCreateDeviceRGB(), components: [0, 0, 0, 0.6])!)
            c.setAlpha(0.625)
            c.draw(image, in: CGRect(x: 8, y: 32, width: 2, height: 1))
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
