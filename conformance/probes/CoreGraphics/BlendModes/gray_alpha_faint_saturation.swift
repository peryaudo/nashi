// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BlendModes_gray_alpha_faint_saturation(_ r: Recorder) {
    let full = CGRect(x: 0, y: 0, width: 24, height: 24)
    for destinationAlpha in [0.5, 1] as [CGFloat] {
        for sourceAlpha in [0, 0.05, 0.25] as [CGFloat] {
            let c = CGContext(data: nil, width: 24, height: 24, bitsPerComponent: 8, bytesPerRow: 0,
                              space: CGColorSpaceCreateDeviceGray(),
                              bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            c.setFillColor(gray: 0.8, alpha: destinationAlpha)
            c.fill(full)
            c.setBlendMode(.saturation)
            c.setFillColor(gray: 0.35, alpha: sourceAlpha)
            c.fill(full)
            let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
            let offset = 12 * c.bytesPerRow + 12 * 2
            r.record("destination \(Int(destinationAlpha * 100)) source \(Int(sourceAlpha * 100))",
                     (0..<2).map { Double(bytes[offset + $0]) / 255 }, as: .sample)
        }
    }
}
