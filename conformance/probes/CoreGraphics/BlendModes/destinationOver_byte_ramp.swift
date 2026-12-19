// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BlendModes_destinationOver_byte_ramp(_ r: Recorder) {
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
    let components: [CGFloat] = [0, 1, 17, 63, 127, 128, 129, 191, 254, 255]
    let alphas: [CGFloat] = [0, 1, 63, 127, 128, 191, 254, 255]
    var results: [[[Double]]] = []
    for component in components {
        for alpha in alphas {
            let c = bitmap()
            let v = component / 255
            let a = alpha / 255
            c.setFillColor(red: v, green: 0.25, blue: 1 - v, alpha: a)
            c.fill(full)
            c.setBlendMode(.destinationOver)
            c.setFillColor(red: 1 - v, green: v, blue: 0.75, alpha: 1 - a)
            c.fill(center)
            results.append(samples(c))
        }
        // Hold one alpha fixed while varying the other, including both opaque.
        for alpha in alphas {
            let c = bitmap()
            let v = component / 255
            c.setFillColor(red: 0.25, green: v, blue: 1 - v, alpha: 1)
            c.fill(full)
            c.setBlendMode(.destinationOver)
            c.setFillColor(red: v, green: 0.75, blue: 1 - v, alpha: alpha / 255)
            c.fill(center)
            results.append(samples(c))
        }
        for alpha in alphas {
            let c = bitmap()
            let v = component / 255
            c.setFillColor(red: 0.25, green: v, blue: 1 - v, alpha: alpha / 255)
            c.fill(full)
            c.setBlendMode(.destinationOver)
            c.setFillColor(red: v, green: 0.75, blue: 1 - v, alpha: 1)
            c.fill(center)
            results.append(samples(c))
        }
    }
    r.record("bytes", results, as: .sample)
}
