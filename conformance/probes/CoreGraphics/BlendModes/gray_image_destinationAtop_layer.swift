// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_BlendModes_gray_image_destinationAtop_layer(_ r: Recorder) {
    // Gray and alpha bytes, premultiplied.
    let destinationAlphas = [0, 64, 128, 191, 255]
    let sourceAlphas = [0, 1, 64, 128, 153, 191, 254, 255]
    var destinations: [(Int, Int)] = []
    for alpha in destinationAlphas {
        for gray in Set([0, 2, 4].map { alpha * $0 / 4 }).sorted() { destinations.append((gray, alpha)) }
    }
    var sources: [[UInt8]] = []
    for alpha in sourceAlphas {
        for gray in Set([0, 1, 3, 4].map { alpha * $0 / 4 }).sorted() { sources.append([UInt8(gray), UInt8(alpha)]) }
    }
    for pixel in sources {
        let provider = CGDataProvider(data: Data(pixel) as CFData)!
        let image = CGImage(width: 1, height: 1, bitsPerComponent: 8, bitsPerPixel: 16, bytesPerRow: 2,
                            space: CGColorSpaceCreateDeviceGray(),
                            bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                            provider: provider, decode: nil, shouldInterpolate: false, intent: .defaultIntent)!
        var rows: [[[Double]]] = []
        for (gray, alpha) in destinations {
            let c = CGContext(data: nil, width: 4, height: 1, bitsPerComponent: 8, bytesPerRow: 0,
                              space: CGColorSpaceCreateDeviceGray(),
                              bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            c.interpolationQuality = .none
            c.beginTransparencyLayer(auxiliaryInfo: nil)
            c.setFillColor(gray: alpha == 0 ? 0 : CGFloat(gray) / CGFloat(alpha), alpha: CGFloat(alpha) / 255)
            c.fill(CGRect(x: 0, y: 0, width: 4, height: 1))
            c.setBlendMode(.destinationAtop)
            // Column 0 is half covered, column 1 is covered, column 3 is outside.
            c.draw(image, in: CGRect(x: 0.5, y: 0, width: 2.5, height: 1))
            c.endTransparencyLayer()
            let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
            rows.append([0, 1, 3].map { x in [Double(bytes[2 * x]) / 255, Double(bytes[2 * x + 1]) / 255] })
        }
        r.record("source \(pixel[0]) \(pixel[1])", rows, as: .sample)
    }
}
