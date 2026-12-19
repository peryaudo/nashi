// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Shadows_eucalyptus_prairie_course(_ r: Recorder) {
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
            c.setShadow(offset: CGSize(width: 56, height: 0), blur: 3.5, color: CGColor(colorSpace: CGColorSpaceCreateDeviceRGB(), components: [0, 0, 0, 1])!)
            c.setStrokeColor(red: 1, green: 0.4, blue: 0, alpha: 1)
            c.setLineWidth(4)
            c.setLineCap(.butt)
            c.move(to: CGPoint(x: 8, y: 32))
            c.addLine(to: CGPoint(x: 40, y: 32))
            c.strokePath()
        }
        let rows = (0...63).map { y in
            (0...111).map { x in
                let index = ((height - 1 - y) * width + x) * 4
                return Double(buffer[index + 3]) / 255
            }
        }
        r.record("rows", rows, as: .sample)
    }
}
