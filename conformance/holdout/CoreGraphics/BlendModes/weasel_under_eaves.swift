// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BlendModes_weasel_under_eaves(_ r: Recorder) {
    let full = CGRect(x: 0, y: 0, width: 24, height: 24)
    for destinationAlpha in [0, 0.4, 0.9, 1] as [CGFloat] {
        for sourceAlpha in [1, 0.45] as [CGFloat] {
            let c = CGContext(data: nil, width: 24, height: 24, bitsPerComponent: 8, bytesPerRow: 0,
                              space: CGColorSpaceCreateDeviceGray(),
                              bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            c.setFillColor(gray: 0.3, alpha: destinationAlpha)
            c.fill(full)
            c.setBlendMode(.color)
            c.setFillColor(gray: 0.85, alpha: sourceAlpha)
            // The left column of this fill is half covered.
            c.fill(CGRect(x: 6.5, y: 0, width: 9, height: 24))
            let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
            // Stored gray and alpha outside, in the half-covered column and inside.
            let samples = [2, 6, 12].map { column in
                let offset = 12 * c.bytesPerRow + column * 2
                return (0..<2).map { Double(bytes[offset + $0]) / 255 }
            }
            r.record("destination \(Int(destinationAlpha * 100)) source \(Int(sourceAlpha * 100))",
                     samples, as: .sample)
        }
    }
}
