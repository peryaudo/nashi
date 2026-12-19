// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BlendModes_mouflon_beyond_orchard(_ r: Recorder) {
    let full = CGRect(x: 0, y: 0, width: 24, height: 24)
    let center = CGRect(x: 8, y: 0, width: 8, height: 24)
    var results: [[[Double]]] = []
    let opacities: [CGFloat] = [1, 0.75]
    for opacity in opacities {
        let c = CGContext(data: nil, width: 24, height: 24, bitsPerComponent: 8, bytesPerRow: 0,
                          space: CGColorSpaceCreateDeviceRGB(),
                          bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        c.setFillColor(red: 0.7, green: 0.25, blue: 0.85, alpha: 0.65)
        c.fill(full)
        c.setBlendMode(.destinationOver)
        c.setAlpha(0.4)
        c.beginTransparencyLayer(auxiliaryInfo: nil)
        c.setBlendMode(.normal)
        c.setFillColor(red: 0.35, green: 0.8, blue: 0.15, alpha: opacity)
        c.fill(center)
        c.endTransparencyLayer()
        let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
        results.append([4, 12, 20].map { x in
            let offset = 12 * c.bytesPerRow + x * 4
            return (0..<4).map { Double(bytes[offset + $0]) / 255 }
        })
    }
    r.record("samples", results, as: .sample)
}
