// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_BlendModes_alpha_only_layer_pixels_compositing(_ r: Recorder) {
    let full = CGRect(x: 0, y: 0, width: 24, height: 24)
    let modes: [(String, CGBlendMode)] = [("clear", .clear), ("sourceIn", .sourceIn), ("sourceOut", .sourceOut), ("sourceAtop", .sourceAtop), ("destinationOver", .destinationOver), ("destinationIn", .destinationIn), ("destinationOut", .destinationOut), ("destinationAtop", .destinationAtop), ("xor", .xor), ("plusDarker", .plusDarker), ("plusLighter", .plusLighter)]
    // Premultiplied RGBA pixels, translucent.
    let pixels: [[UInt8]] = [[20, 200, 30, 204], [200, 20, 30, 204], [20, 30, 40, 102]]
    for pixel in pixels {
        let provider = CGDataProvider(data: Data(pixel) as CFData)!
        let image = CGImage(width: 1, height: 1, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: 4,
                            space: CGColorSpaceCreateDeviceRGB(),
                            bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                            provider: provider, decode: nil, shouldInterpolate: false, intent: .defaultIntent)!
        for (name, mode) in modes {
            for destinationAlpha in [0.25, 0.5, 0.75] as [CGFloat] {
                for tiled in [true, false] {
                    let c = CGContext(data: nil, width: 24, height: 24, bitsPerComponent: 8, bytesPerRow: 0,
                                      space: CGColorSpaceCreateDeviceGray(),
                                      bitmapInfo: CGImageAlphaInfo.alphaOnly.rawValue)!
                    c.interpolationQuality = .none
                    c.beginTransparencyLayer(auxiliaryInfo: nil)
                    c.setFillColor(gray: 0.8, alpha: destinationAlpha)
                    c.fill(full)
                    c.setBlendMode(mode)
                    if tiled {
                        c.clip(to: CGRect(x: 8, y: 0, width: 8, height: 24))
                        c.draw(image, in: CGRect(x: 0, y: 0, width: 8, height: 8), byTiling: true)
                    } else {
                        c.draw(image, in: CGRect(x: 8, y: 0, width: 8, height: 24), byTiling: false)
                    }
                    c.endTransparencyLayer()
                    let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
                    // Stored byte outside and inside the image band.
                    let samples = [4, 12].map { column in
                        Double(bytes[12 * c.bytesPerRow + column]) / 255
                    }
                    r.record("\(name) pixel \(pixel[0]) \(pixel[1]) \(pixel[2]) \(pixel[3]) destination \(Int(destinationAlpha * 100)) \(tiled ? "tiled" : "single")", samples, as: .sample)
                }
            }
        }
    }
}
