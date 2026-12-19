// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BlendModes_destinationAtop_limits(_ r: Recorder) {
    func bitmap(_ format: CGImageAlphaInfo = .premultipliedLast) -> CGContext {
        CGContext(data: nil, width: 24, height: 24, bitsPerComponent: 8, bytesPerRow: 0,
                  space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: format.rawValue)!
    }
    func samples(_ c: CGContext, _ xs: [Int] = [4, 12, 20]) -> [[Double]] {
        let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
        return xs.map { x in
            let offset = 12 * c.bytesPerRow + x * 4
            return (0..<4).map { channel in Double(bytes[offset + channel]) / 255 }
        }
    }
    let full = CGRect(x: 0, y: 0, width: 24, height: 24)
    let center = CGRect(x: 8, y: 0, width: 8, height: 24)
    let pairs: [([CGFloat], [CGFloat])] = [([0, 0.5, 1], [1, 0.5, 0]), ([1, 0, 0.5], [1, 0, 0.5]), ([0.5, 1, 0], [0, 1, 0.5]), ([0.8, 0.1, 0.4], [0.5, 0.5, 0.5]), ([0.5, 0.5, 0.5], [0.2, 0.9, 0.6]), ([0.5, 0.5, 0.5], [0.2, 0.2, 0.2]), ([0.5, 0.5, 0.5], [1, 0, 0.5]),
        ([1, 1, 1], [0.5, 0.5, 0.5]),
        ([0.8, 0.1, 0.4], [0, 0, 0]),
        ([0.8, 0.1, 0.4], [1, 1, 1]),
        ([0, 0, 0], [0.2, 0.9, 0.6]),
        ([1, 1, 1], [0.2, 0.9, 0.6]),
        ([0, 0, 0], [1, 1, 1]),
        ([1, 1, 1], [0, 0, 0])]
    let alphas: [(CGFloat, CGFloat)] = [(1, 1)]
    var results: [[[Double]]] = []
    for (d, s) in pairs {
        for (da, sa) in alphas {
            let c = bitmap()
            c.setFillColor(red: d[0], green: d[1], blue: d[2], alpha: da)
            c.fill(full)
            c.setBlendMode(.destinationAtop)
            c.setFillColor(red: s[0], green: s[1], blue: s[2], alpha: sa)
            c.fill(center)
            results.append(samples(c))
        }
    }
    r.record("samples", results, as: .sample)
}
