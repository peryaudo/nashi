// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BlendModes_bounded_group_composite(_ r: Recorder) {
    let full = CGRect(x: 0, y: 0, width: 32, height: 24)
    let bounds = CGRect(x: 8, y: 0, width: 16, height: 24)
    let painted = CGRect(x: 0, y: 0, width: 16, height: 24)
    var results: [[[Double]]] = []
    for bounded in [true, false] {
        let c = CGContext(data: nil, width: 32, height: 24, bitsPerComponent: 8, bytesPerRow: 0,
                          space: CGColorSpaceCreateDeviceRGB(),
                          bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        c.setFillColor(red: 0.8, green: 0.2, blue: 0.4, alpha: 0.8)
        c.fill(full)
        c.setBlendMode(.copy)
        c.setAlpha(0.5)
        if bounded {
            c.beginTransparencyLayer(in: bounds, auxiliaryInfo: nil)
        } else {
            c.clip(to: bounds)
            c.beginTransparencyLayer(auxiliaryInfo: nil)
        }
        c.setBlendMode(.normal)
        c.setFillColor(red: 0.2, green: 0.9, blue: 0.6, alpha: 0.6)
        c.fill(painted)
        c.endTransparencyLayer()
        let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
        results.append([4, 12, 20, 28].map { x in
            let offset = 12 * c.bytesPerRow + x * 4
            return (0..<4).map { Double(bytes[offset + $0]) / 255 }
        })
    }
    r.record("samples", results, as: .sample)
}
