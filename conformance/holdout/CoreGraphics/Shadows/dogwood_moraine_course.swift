// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Shadows_dogwood_moraine_course(_ r: Recorder) {
    let width = 1024
    let height = 512
    var bytes = [UInt8](repeating: 0, count: width * height * 4)
    bytes.withUnsafeMutableBytes { buffer in
        do {
            let c = CGContext(data: buffer.baseAddress, width: width, height: height,
                              bitsPerComponent: 8, bytesPerRow: width * 4,
                              space: CGColorSpaceCreateDeviceRGB(),
                              bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            c.setFillColor(red: 1, green: 0.4, blue: 0, alpha: 1)
            c.setShadow(offset: CGSize(width: 400, height: 0), blur: 224, color: CGColor(colorSpace: CGColorSpaceCreateDeviceRGB(), components: [0, 0, 0, 1])!)
            c.fill(CGRect(x: 32, y: 64, width: 256, height: 384))
        }
        let row = (288...1023).map { x in
            Double(buffer[((height - 1 - 256) * width + x) * 4 + 3]) / 255
        }
        r.record("row", row, as: .sample)
        let column = (0...511).map { y in
            Double(buffer[((height - 1 - y) * width + 560) * 4 + 3]) / 255
        }
        r.record("column", column, as: .sample)
    }
}
