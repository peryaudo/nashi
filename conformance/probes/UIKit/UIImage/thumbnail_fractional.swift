// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_thumbnail_fractional(_ r: Recorder) {
    func row(_ image: UIImage) -> [String: Any] {
        var result: [String: Any] = [
            "size": [Double(image.size.width), Double(image.size.height)], "scale": Double(image.scale),
            "orientation": image.imageOrientation.rawValue
        ]
        if let cg = image.cgImage {
            result["pixels"] = [cg.width, cg.height]
            result["bits"] = cg.bitsPerComponent
            result["pixelBits"] = cg.bitsPerPixel
            result["alpha"] = Int(cg.alphaInfo.rawValue)
            result["bitmap"] = Int(cg.bitmapInfo.rawValue)
            result["space"] = (cg.colorSpace?.name).map { $0 as String } ?? ""
            result["model"] = Int(cg.colorSpace?.model.rawValue ?? -1)
        }
        return result
    }
    // Stored pixels well inside each quadrant and near each corner.
    func samples(_ image: UIImage) -> [[Double]] {
        guard let cg = image.cgImage, cg.width >= 8, cg.height >= 8, cg.width <= 256, cg.height <= 256,
              let c = CGContext(data: nil, width: cg.width, height: cg.height, bitsPerComponent: 8,
                                bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
              let data = c.data else { return [] }
        c.interpolationQuality = .none
        c.setBlendMode(.copy)
        c.draw(cg, in: CGRect(x: 0, y: 0, width: cg.width, height: cg.height))
        let bytes = data.assumingMemoryBound(to: UInt8.self)
        let w = cg.width, h = cg.height
        let points = [(w/4, h/4), (3*w/4, h/4), (w/4, 3*h/4), (3*w/4, 3*h/4),
                      (2, 2), (w-3, 2), (2, h-3), (w-3, h-3)]
        let result = points.map { x, y in
            (0..<4).map { Double(bytes[y*c.bytesPerRow+x*4+$0])/255 }
        }
        withExtendedLifetime(c) {}
        return result
    }
    func bitmap() -> CGImage {
        let colors: [[UInt8]] = [[210, 60, 20, 255], [30, 180, 90, 255], [40, 70, 220, 255], [180, 100, 20, 255]]
        var bytes = [UInt8]()
        for y in 0..<24 {
            for x in 0..<40 { bytes += colors[(y < 12 ? 0 : 2) + (x < 20 ? 0 : 1)] }
        }
        return CGImage(width: 40, height: 24, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: 160,
                       space: CGColorSpace(name: CGColorSpace.sRGB)!,
                       bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                       provider: CGDataProvider(data: Data(bytes) as CFData)!, decode: nil,
                       shouldInterpolate: false, intent: .defaultIntent)!
    }
    do {
        let source = UIImage(cgImage: bitmap(), scale: 1, orientation: .up)
        let image = source.preparingThumbnail(of: CGSize(width: 15.3, height: 10.7))
        r.record("up1", image.map(row) as Any?)
        if let image { r.record("up1 samples", samples(image), as: .sample) }
    }
    do {
        let source = UIImage(cgImage: bitmap(), scale: 2, orientation: .up)
        let image = source.preparingThumbnail(of: CGSize(width: 15.3, height: 10.7))
        r.record("up2", image.map(row) as Any?)
        if let image { r.record("up2 samples", samples(image), as: .sample) }
    }
    do {
        let source = UIImage(cgImage: bitmap(), scale: 1, orientation: .right)
        let image = source.preparingThumbnail(of: CGSize(width: 15.3, height: 10.7))
        r.record("right1", image.map(row) as Any?)
        if let image { r.record("right1 samples", samples(image), as: .sample) }
    }
    do {
        let source = UIImage(cgImage: bitmap(), scale: 2, orientation: .right)
        let image = source.preparingThumbnail(of: CGSize(width: 15.3, height: 10.7))
        r.record("right2", image.map(row) as Any?)
        if let image { r.record("right2 samples", samples(image), as: .sample) }
    }
}
