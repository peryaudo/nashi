// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_BlendModes_walrus_under_tiles(_ r: Recorder) {
    let c = CGContext(data: nil, width: 24, height: 24, bitsPerComponent: 8, bytesPerRow: 0,
                      space: CGColorSpaceCreateDeviceRGB(),
                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    let provider = CGDataProvider(data: Data([UInt8]([31, 140, 92, 179])) as CFData)!
    let image = CGImage(width: 1, height: 1, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: 4,
                        space: CGColorSpaceCreateDeviceRGB(),
                        bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                        provider: provider, decode: nil, shouldInterpolate: false, intent: .defaultIntent)!
    c.interpolationQuality = .none
    func samples() -> [[Double]] {
        let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
        return [3, 12, 3+17, 22].map { x in
            let offset = 12 * c.bytesPerRow + x * 4
            return (0..<4).map { Double(bytes[offset + $0]) / 255 }
        }
    }
    let full = CGRect(x: 0, y: 0, width: 24, height: 24)
    // Half-covered left and right edges around the sampled interior.
    let partial = CGRect(x: 3.5, y: 0, width: 17, height: 24)
    for tiled in [true, false] {
        c.saveGState()
        c.clear(full)
        c.setFillColor(red: 0.8, green: 0.1, blue: 0.4, alpha: 0.75)
        c.fill(full)
        c.setBlendMode(.sourceIn)
        if tiled {
            c.clip(to: partial)
            c.draw(image, in: CGRect(x: 0, y: 0, width: 8, height: 8), byTiling: true)
        } else {
            c.draw(image, in: partial, byTiling: false)
        }
        r.record(tiled ? "tiled" : "single", samples(), as: .sample)
        c.restoreGState()
    }
}
