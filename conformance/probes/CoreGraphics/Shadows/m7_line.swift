// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Shadows_m7_line(_ r: Recorder) {
    let width = 112
    let height = 64
    var bytes = [UInt8](repeating: 0, count: width * height * 4)
    bytes.withUnsafeMutableBytes { buffer in
        do {
            let c = CGContext(data: buffer.baseAddress, width: width, height: height,
                              bitsPerComponent: 8, bytesPerRow: width * 4,
                              space: CGColorSpaceCreateDeviceRGB(),
                              bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            c.setFillColor(red: 1, green: 0.4, blue: 0, alpha: 1)
            c.setStrokeColor(red: 1, green: 0.4, blue: 0, alpha: 1)
            c.setLineWidth(6)
            c.setLineWidth(4)
            c.setShadow(offset: CGSize(width: 56, height: 0), blur: 4, color: CGColor(colorSpace: CGColorSpaceCreateDeviceRGB(), components: [0, 0, 0, 1])!)
            c.move(to: CGPoint(x: 8, y: 32))
            c.addLine(to: CGPoint(x: 40, y: 32))
            c.strokePath()
        }
        let column = (0..<height).map { y in Double(buffer[((height - 1 - y) * width + 80) * 4 + 3]) / 255 }
        let row = (48..<width).map { x in Double(buffer[((height - 1 - 32) * width + x) * 4 + 3]) / 255 }
        r.record("column", column, as: .sample)
        r.record("row", row, as: .sample)
        r.record("outside", (0..<4).map { Double(buffer[$0]) / 255 }, as: .sample)
    }
}
