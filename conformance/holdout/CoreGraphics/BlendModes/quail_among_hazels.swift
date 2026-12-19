// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BlendModes_quail_among_hazels(_ r: Recorder) {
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
    let pairs: [([CGFloat], [CGFloat])] = [([0.18, 0.72, 0.92], [0.86, 0.32, 0.63]), ([0.63, 0.24, 0.12], [0.34, 0.82, 0.16])]
    let alphas: [(CGFloat, CGFloat)] = [(1, 1), (1, 0.7), (0.4, 1), (0.4, 0.7), (0, 0.7)]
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
