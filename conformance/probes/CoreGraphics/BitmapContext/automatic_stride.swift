// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_automatic_stride(_ r: Recorder) {
    for width in [1, 10, 16, 17, 100] {
        let c = CGContext(data: nil, width: width, height: 20, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        r.record("width_\(width)", [c.width, c.height, c.bytesPerRow, c.bitsPerPixel, c.bitsPerComponent, Int(c.alphaInfo.rawValue), Int(c.bitmapInfo.rawValue)])
        r.record("space_\(width)", c.colorSpace == CGColorSpaceCreateDeviceRGB())
        r.record("data_\(width)", c.data != nil)
    }
}
