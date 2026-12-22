// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_BlendModes_alpha_only_layer_orders_compositing(_ r: Recorder) {
    let full = CGRect(x: 0, y: 0, width: 24, height: 24)
    let modes: [(String, CGBlendMode)] = [("clear", .clear), ("sourceIn", .sourceIn), ("sourceOut", .sourceOut), ("sourceAtop", .sourceAtop), ("destinationOver", .destinationOver), ("destinationIn", .destinationIn), ("destinationOut", .destinationOut), ("destinationAtop", .destinationAtop), ("xor", .xor), ("plusDarker", .plusDarker), ("plusLighter", .plusLighter)]
    // Label, pixel bytes in memory order, alpha layout, byte order.
    let images: [(String, [UInt8], CGImageAlphaInfo, UInt32)] = [
        ("skip last high", [200, 40, 60, 90], .noneSkipLast, 0),
        ("skip last low", [20, 180, 60, 250], .noneSkipLast, 0),
        ("opaque packed", [200, 40, 60], .none, 0),
        ("skip first", [90, 200, 40, 60], .noneSkipFirst, 0),
        ("first red low", [204, 20, 200, 30], .premultipliedFirst, 0),
        ("first red high", [204, 200, 20, 30], .premultipliedFirst, 0),
        ("first faint", [102, 10, 30, 40], .premultipliedFirst, 0),
        ("straight first", [204, 30, 250, 40], .first, 0),
        ("little first", [30, 200, 20, 204], .premultipliedFirst, CGBitmapInfo.byteOrder32Little.rawValue),
        ("little skip", [60, 40, 200, 90], .noneSkipFirst, CGBitmapInfo.byteOrder32Little.rawValue)
    ]
    for (label, pixel, alphaInfo, byteOrder) in images {
        let provider = CGDataProvider(data: Data(pixel) as CFData)!
        guard let image = CGImage(width: 1, height: 1, bitsPerComponent: 8, bitsPerPixel: pixel.count * 8,
                                  bytesPerRow: pixel.count,
                                  space: CGColorSpaceCreateDeviceRGB(),
                                  bitmapInfo: CGBitmapInfo(rawValue: alphaInfo.rawValue | byteOrder),
                                  provider: provider, decode: nil, shouldInterpolate: false,
                                  intent: .defaultIntent) else {
            r.record(label, "no image")
            continue
        }
        for (name, mode) in modes {
            for destinationAlpha in [0.25, 0.5, 0.75] as [CGFloat] {
                for placement in ["single", "tiled"] {
                    let c = CGContext(data: nil, width: 24, height: 24, bitsPerComponent: 8, bytesPerRow: 0,
                                      space: CGColorSpaceCreateDeviceGray(),
                                      bitmapInfo: CGImageAlphaInfo.alphaOnly.rawValue)!
                    c.interpolationQuality = .none
                    c.beginTransparencyLayer(auxiliaryInfo: nil)
                    c.setFillColor(gray: 0.8, alpha: destinationAlpha)
                    c.fill(full)
                    c.setBlendMode(mode)
                    let band = CGRect(x: 8, y: 0, width: 8, height: 24)
                    if placement == "tiled" {
                        c.clip(to: band)
                        c.draw(image, in: CGRect(x: 0, y: 0, width: 8, height: 8), byTiling: true)
                    } else {
                        c.draw(image, in: band, byTiling: false)
                    }
                    c.endTransparencyLayer()
                    let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
                    // Stored byte outside and inside the image band.
                    let samples = [4, 12].map { column in
                        Double(bytes[12 * c.bytesPerRow + column]) / 255
                    }
                    r.record("\(name) \(label) destination \(Int(destinationAlpha * 100)) \(placement)", samples, as: .sample)
                }
            }
        }
    }
}
