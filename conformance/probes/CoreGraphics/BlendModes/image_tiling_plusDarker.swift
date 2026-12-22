// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_BlendModes_image_tiling_plusDarker(_ r: Recorder) {
    let c = CGContext(data: nil, width: 24, height: 24, bitsPerComponent: 8, bytesPerRow: 0,
                      space: CGColorSpaceCreateDeviceRGB(),
                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    let provider = CGDataProvider(data: Data([UInt8]([91, 42, 122, 153])) as CFData)!
    let image = CGImage(width: 1, height: 1, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: 4,
                        space: CGColorSpaceCreateDeviceRGB(),
                        bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                        provider: provider, decode: nil, shouldInterpolate: false, intent: .defaultIntent)!
    c.interpolationQuality = .none
    func samples() -> [[Double]] {
        let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
        return [4, 12, 4+15, 22].map { x in
            let offset = 12 * c.bytesPerRow + x * 4
            return (0..<4).map { Double(bytes[offset + $0]) / 255 }
        }
    }
    let full = CGRect(x: 0, y: 0, width: 24, height: 24)
    // Half-covered left and right edges around the sampled interior.
    let partial = CGRect(x: 4.5, y: 0, width: 15, height: 24)
    for tiled in [true, false] {
        c.saveGState()
        c.clear(full)
        c.setFillColor(red: 0.05, green: 0.9, blue: 0.7, alpha: 0.5)
        c.fill(full)
        c.setBlendMode(.plusDarker)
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
