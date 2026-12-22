// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BlendModes_pelican_through_slit(_ r: Recorder) {
    let full = CGRect(x: 0, y: 0, width: 24, height: 24)
    for painted in [true, false] {
        let c = CGContext(data: nil, width: 24, height: 24, bitsPerComponent: 8, bytesPerRow: 0,
                          space: CGColorSpaceCreateDeviceRGB(),
                          bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        c.setFillColor(red: 0.8, green: 0.1, blue: 0.4, alpha: 0.5)
        c.fill(full)
        // Antialiased rectangular clip with half-covered left and right columns.
        c.clip(to: CGRect(x: 3.5, y: 0, width: 17, height: 24))
        c.setBlendMode(.colorDodge)
        c.beginTransparencyLayer(auxiliaryInfo: nil)
        if painted {
            c.setFillColor(red: 0.2, green: 0.9, blue: 0.6, alpha: 0.6)
            c.fill(full)
        }
        c.endTransparencyLayer()
        let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
        let samples = [3, 12, 3+17, 22].map { column in
            let offset = 12 * c.bytesPerRow + column * 4
            return (0..<4).map { Double(bytes[offset + $0]) / 255 }
        }
        r.record(painted ? "painted" : "empty", samples, as: .sample)
    }
}
