// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BlendModes_gray_alpha_saturation(_ r: Recorder) {
    let full = CGRect(x: 0, y: 0, width: 24, height: 24)
    for (label, sourceAlpha) in [("opaque", CGFloat(1)), ("translucent", CGFloat(0.6))] {
        let c = CGContext(data: nil, width: 24, height: 24, bitsPerComponent: 8, bytesPerRow: 0,
                          space: CGColorSpaceCreateDeviceGray(),
                          bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        c.setFillColor(gray: 0.8, alpha: 0.5)
        c.fill(full)
        c.setBlendMode(.saturation)
        c.setFillColor(gray: 0.35, alpha: sourceAlpha)
        c.fill(CGRect(x: 8, y: 0, width: 8, height: 24))
        let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
        // Stored components inside and outside the filled band.
        let samples = [4, 12].map { x in
            let offset = 12 * c.bytesPerRow + x * 2
            return (0..<2).map { Double(bytes[offset + $0]) / 255 }
        }
        r.record(label, samples, as: .sample)
    }
}
