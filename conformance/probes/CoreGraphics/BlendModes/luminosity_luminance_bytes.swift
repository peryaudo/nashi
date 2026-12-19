// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BlendModes_luminosity_luminance_bytes(_ r: Recorder) {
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
    let pairs: [([CGFloat], [CGFloat])] = [
        ([127, 128, 129], [255, 0, 0]),
        ([128, 129, 127], [0, 255, 0]),
        ([129, 127, 128], [0, 0, 255]),
        ([255, 0, 0], [127, 128, 129]),
        ([0, 255, 0], [128, 129, 127]),
        ([0, 0, 255], [129, 127, 128]),
        ([127, 128, 129], [129, 128, 127]),
        ([250, 248, 245], [255, 0, 128]),
        ([5, 7, 10], [0, 255, 128]),
        ([255, 0, 128], [250, 248, 245]),
        ([0, 255, 128], [5, 7, 10]),
        ([255, 255, 0], [0, 0, 255]),
        ([0, 0, 255], [255, 255, 0]),
        ([255, 0, 0], [0, 255, 255]),
        ([0, 255, 255], [255, 0, 0])
    ]
    let alphas: [(CGFloat, CGFloat)] = [(1, 1), (1, 0.5), (0.5, 1), (0.5, 0.5)]
    var results: [[[Double]]] = []
    for (d, s) in pairs {
        for (da, sa) in alphas {
            let c = bitmap()
            c.setFillColor(red: d[0] / 255, green: d[1] / 255, blue: d[2] / 255, alpha: da)
            c.fill(full)
            c.setBlendMode(.luminosity)
            c.setFillColor(red: s[0] / 255, green: s[1] / 255, blue: s[2] / 255, alpha: sa)
            c.fill(center)
            results.append(samples(c))
        }
    }
    r.record("bytes", results, as: .sample)
}
