// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_current_image_snapshot(_ r: Recorder) {
    func sizeValues(_ size: CGSize) -> [Double] {
        [Double(size.width), Double(size.height)]
    }

    func pixels(_ im: UIImage, _ points: [(Int, Int)]) -> [[Double]] {
        guard let cg = im.cgImage,
              let space = CGColorSpace(name: CGColorSpace.sRGB),
              let c = CGContext(data: nil, width: cg.width, height: cg.height, bitsPerComponent: 8,
                                bytesPerRow: 0, space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
              let data = c.data else { return [] }
        c.interpolationQuality = .none
        c.setBlendMode(.copy)
        c.draw(cg, in: CGRect(x: 0, y: 0, width: cg.width, height: cg.height))
        let bytes = data.assumingMemoryBound(to: UInt8.self)
        let result = points.map { x, y in
            (0..<4).map { Double(bytes[y * c.bytesPerRow + x * 4 + $0]) / 255 }
        }
        withExtendedLifetime(c) {}
        return result
    }
    func info(_ im: UIImage) -> [String: Any] {
        var result: [String: Any] = ["size": sizeValues(im.size), "scale": Double(im.scale), "orientation": im.imageOrientation.rawValue]
        if let cg = im.cgImage {
            result["width"] = cg.width
            result["height"] = cg.height
            result["bits"] = [cg.bitsPerComponent, cg.bitsPerPixel]
            result["alpha"] = cg.alphaInfo.rawValue
            result["bitmap"] = cg.bitmapInfo.rawValue
            result["space"] = cg.colorSpace?.name as String?
            result["model"] = cg.colorSpace?.model.rawValue
        }
        return result
    }
    let f = UIGraphicsImageRendererFormat()
    f.scale = 2
    f.opaque = false
    f.preferredRange = .standard
    let renderer = UIGraphicsImageRenderer(bounds: CGRect(x: 0, y: 0, width: 40, height: 30), format: f)

    var before: UIImage?
    var after: UIImage?
    var transformed: UIImage?
    let final = renderer.image { c in
        before = c.currentImage
        r.record("identity", before === c.currentImage)
        c.cgContext.setFillColor(red: 1, green: 0, blue: 0, alpha: 1)
        c.fill(CGRect(x: 4, y: 4, width: 12, height: 12))
        after = c.currentImage
        c.cgContext.translateBy(x: 6, y: 0)
        c.clip(to: CGRect(x: 0, y: 6, width: 6, height: 6))
        transformed = c.currentImage
    }
    for (i, im) in [before!, after!, transformed!, final].enumerated() {
        r.record("info_" + String(i), info(im))
        let points = [(18,18),(28,28),(50,40)]
        if let cg = im.cgImage {
            for (index, point) in points.enumerated() {
                let key = "pixel_" + String(i) + "_" + String(index)
                if point.0 < cg.width && point.1 < cg.height {
                    r.record(key, pixels(im, [point]), as: .sample)
                } else {
                    r.record(key, "outside image")
                }
            }
        }
    }
}
