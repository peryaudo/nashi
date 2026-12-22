// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_BlendModes_gray_layer_image_compositing(_ r: Recorder) {
    let full = CGRect(x: 0, y: 0, width: 24, height: 24)
    let modes: [(String, CGBlendMode)] = [("copy", .copy), ("clear", .clear), ("sourceIn", .sourceIn), ("sourceOut", .sourceOut), ("sourceAtop", .sourceAtop), ("destinationOver", .destinationOver), ("destinationIn", .destinationIn), ("destinationOut", .destinationOut), ("destinationAtop", .destinationAtop), ("xor", .xor), ("plusDarker", .plusDarker), ("plusLighter", .plusLighter)]
    let formats: [(String, CGImageAlphaInfo, Int)] = [("none", .none, 1), ("premultipliedLast", .premultipliedLast, 2),
                                                      ("noneSkipLast", .noneSkipLast, 2)]
    // Label, pixel bytes in memory order, gray color space, alpha layout, byte order, bits per component.
    let images: [(String, [UInt8], Bool, CGImageAlphaInfo, UInt32, Int)] = [
        ("rgb translucent", [91, 42, 122, 153], false, .premultipliedLast, 0, 8),
        ("rgb opaque", [200, 40, 60], false, .none, 0, 8),
        ("rgb straight", [30, 250, 40, 204], false, .last, 0, 8),
        ("gray opaque", [60], true, .none, 0, 8),
        ("gray translucent", [40, 204], true, .premultipliedLast, 0, 8)
    ]
    for (label, pixel, gray, alphaInfo, byteOrder, bits) in images {
        let provider = CGDataProvider(data: Data(pixel) as CFData)!
        guard let image = CGImage(width: 1, height: 1, bitsPerComponent: bits, bitsPerPixel: pixel.count * 8,
                                  bytesPerRow: pixel.count,
                                  space: gray ? CGColorSpaceCreateDeviceGray() : CGColorSpaceCreateDeviceRGB(),
                                  bitmapInfo: CGBitmapInfo(rawValue: alphaInfo.rawValue | byteOrder),
                                  provider: provider, decode: nil, shouldInterpolate: false,
                                  intent: .defaultIntent) else {
            r.record(label, "no image")
            continue
        }
        for (name, mode) in modes {
            for (format, info, pixelBytes) in formats {
                for layer in [true, false] {
                    for placement in ["single", "tiled", "half rectangle"] {
                        let c = CGContext(data: nil, width: 24, height: 24, bitsPerComponent: 8, bytesPerRow: 0,
                                          space: CGColorSpaceCreateDeviceGray(), bitmapInfo: info.rawValue)!
                        c.interpolationQuality = .none
                        if layer { c.beginTransparencyLayer(auxiliaryInfo: nil) }
                        c.setFillColor(gray: 0.8, alpha: 0.5)
                        c.fill(full)
                        c.setBlendMode(mode)
                        if placement == "tiled" {
                            c.clip(to: CGRect(x: 8, y: 0, width: 8, height: 24))
                            c.draw(image, in: CGRect(x: 0, y: 0, width: 8, height: 8), byTiling: true)
                        } else {
                            let x: CGFloat = placement == "single" ? 8 : 8.5
                            c.draw(image, in: CGRect(x: x, y: 0, width: 8, height: 24), byTiling: false)
                        }
                        if layer { c.endTransparencyLayer() }
                        let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
                        // Stored bytes outside, in the first column of the image and inside it.
                        let samples = [4, 8, 12].map { x in
                            (0..<pixelBytes).map { Double(bytes[12 * c.bytesPerRow + x * pixelBytes + $0]) / 255 }
                        }
                        r.record("\(name) \(label) \(format) \(layer ? "layer" : "direct") \(placement)",
                                 samples, as: .sample)
                    }
                }
            }
        }
    }
}
