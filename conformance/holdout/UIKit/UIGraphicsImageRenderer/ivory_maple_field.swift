// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_ivory_maple_field(_ r: Recorder) {
    func sizeValues(_ size: CGSize) -> [Double] {
        [Double(size.width), Double(size.height)]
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

    func header(_ data: Data) -> [String: Any] {
        let b = Array(data)
        guard b.count >= 29 else { return ["length": b.count] }
        func word(_ i: Int) -> Int { b[i..<i+4].reduce(0) { ($0 << 8) | Int($1) } }
        var chunks: [String] = []
        var i = 8
        while i + 12 <= b.count {
            let length = word(i)
            guard length <= b.count - i - 12 else { break }
            chunks.append(String(decoding: b[i+4..<i+8], as: UTF8.self))
            i += length + 12
        }
        return ["width": word(16), "height": word(20), "depth": b[24], "type": b[25], "chunks": chunks]
    }
    for range in [UIGraphicsImageRendererFormat.Range.standard, .automatic, .extended, .unspecified] {
        for opaque in [false, true] {
            let f = UIGraphicsImageRendererFormat()
            f.scale = 2
            f.opaque = opaque
            f.preferredRange = range
            let renderer = UIGraphicsImageRenderer(size: CGSize(width: 24, height: 16), format: f)
            let draw: UIGraphicsImageRenderer.DrawingActions = { c in
                c.cgContext.setFillColor(red: 0.3, green: 0.7, blue: 0.2, alpha: 1)
                c.fill(CGRect(x: 2, y: 2, width: 8, height: 10))
                c.cgContext.setFillColor(red: 0.2, green: 0.8, blue: 0.1, alpha: 0.5)
                c.fill(CGRect(x: 14, y: 2, width: 8, height: 10))
            }
            let data = renderer.pngData(actions: draw)
            let key = String(range.rawValue) + "_" + String(opaque)
            r.record("header_" + key, header(data))
            r.record("equal_" + key, [data == renderer.pngData(actions: draw), data == renderer.image(actions: draw).pngData()])
            if let im = UIImage(data: data) {
                r.record("info_" + key, info(im))
                r.record("pixels_" + key, pixels(im, [(12,12),(36,12),(24,28)]), as: .sample)
            } else { r.record("decode_" + key, false) }
        }
    }
}
