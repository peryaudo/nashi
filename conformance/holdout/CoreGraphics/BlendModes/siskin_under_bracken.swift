// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_BlendModes_siskin_under_bracken(_ r: Recorder) {
    let full = CGRect(x: 0, y: 0, width: 24, height: 24)
    let modes: [(String, CGBlendMode)] = [("darken", .darken), ("xor", .xor), ("color", .color)]
    // Label, pixel bytes in memory order, gray color space, alpha layout, byte order, bits per component.
    let images: [(String, [UInt8], Bool, CGImageAlphaInfo, UInt32, Int)] = [
        ("swapped", [70, 30, 130, 153], false, .premultipliedFirst, CGBitmapInfo.byteOrder32Little.rawValue, 8),
        ("ash", [110, 179], true, .premultipliedLast, 0, 8),
        ("deep", [60, 180, 110, 10, 90, 240, 210, 130], false, .premultipliedLast, CGBitmapInfo.byteOrder16Big.rawValue, 16)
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
            for destinationAlpha in [0.4, 0.9] as [CGFloat] {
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
