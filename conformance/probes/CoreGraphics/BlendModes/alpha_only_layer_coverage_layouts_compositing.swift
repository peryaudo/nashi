// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_BlendModes_alpha_only_layer_coverage_layouts_compositing(_ r: Recorder) {
    let full = CGRect(x: 0, y: 0, width: 24, height: 24)
    let modes: [(String, CGBlendMode)] = [("clear", .clear), ("sourceIn", .sourceIn), ("sourceOut", .sourceOut), ("sourceAtop", .sourceAtop), ("destinationOver", .destinationOver), ("destinationIn", .destinationIn), ("destinationOut", .destinationOut), ("destinationAtop", .destinationAtop), ("xor", .xor), ("plusDarker", .plusDarker), ("plusLighter", .plusLighter)]
    // Label, pixel bytes in memory order, gray color space, alpha layout, byte order, bits per component.
    let images: [(String, [UInt8], Bool, CGImageAlphaInfo, UInt32, Int)] = [
        ("little first", [30, 200, 20, 204], false, .premultipliedFirst, CGBitmapInfo.byteOrder32Little.rawValue, 8),
        ("little skip", [60, 40, 200, 90], false, .noneSkipFirst, CGBitmapInfo.byteOrder32Little.rawValue, 8),
        ("little last", [230, 30, 160, 90], false, .premultipliedLast, CGBitmapInfo.byteOrder32Little.rawValue, 8),
        ("first", [204, 20, 200, 30], false, .premultipliedFirst, 0, 8),
        ("skip last", [20, 180, 60, 250], false, .noneSkipLast, 0, 8),
        ("packed", [200, 40, 60], false, .none, 0, 8),
        ("straight last", [30, 250, 40, 204], false, .last, 0, 8),
        ("straight first", [204, 30, 250, 40], false, .first, 0, 8),
        ("gray opaque", [60], true, .none, 0, 8),
        ("gray premultiplied", [40, 204], true, .premultipliedLast, 0, 8),
        ("gray straight", [230, 102], true, .last, 0, 8)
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
            for destinationAlpha in [0.25, 0.75] as [CGFloat] {
                for placement in ["single rectangle", "single clip", "tiled clip"] {
                    let c = CGContext(data: nil, width: 24, height: 24, bitsPerComponent: 8, bytesPerRow: 0,
                                      space: CGColorSpaceCreateDeviceGray(),
                                      bitmapInfo: CGImageAlphaInfo.alphaOnly.rawValue)!
                    c.interpolationQuality = .none
                    c.beginTransparencyLayer(auxiliaryInfo: nil)
                    c.setFillColor(gray: 0.8, alpha: destinationAlpha)
                    c.fill(full)
                    c.setBlendMode(mode)
                    // The left and right columns of the band are half covered.
                    let band = CGRect(x: 8.5, y: 0, width: 8, height: 24)
                    if placement == "single rectangle" {
                        c.draw(image, in: band, byTiling: false)
                    } else {
                        c.clip(to: band)
                        if placement == "tiled clip" {
                            c.draw(image, in: CGRect(x: 0, y: 0, width: 8, height: 8), byTiling: true)
                        } else {
                            c.draw(image, in: full, byTiling: false)
                        }
                    }
                    c.endTransparencyLayer()
                    let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
                    // Stored byte outside, at both half-covered columns and inside.
                    let samples = [4, 8, 12, 16].map { column in
                        Double(bytes[12 * c.bytesPerRow + column]) / 255
                    }
                    r.record("\(name) \(label) destination \(Int(destinationAlpha * 100)) \(placement)", samples, as: .sample)
                }
            }
        }
    }
}
