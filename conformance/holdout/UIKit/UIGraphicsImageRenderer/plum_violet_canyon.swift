// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_plum_violet_canyon(_ r: Recorder) {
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

    func frame(_ data: Data) -> [Int] {
        let b = Array(data)
        var i = 2
        while i + 3 < b.count && b[i] == 255 {
            let marker = b[i+1]
            let length = Int(b[i+2])*256 + Int(b[i+3])
            guard length >= 2, length <= b.count-i-2 else { break }
            if [192, 193, 194].contains(marker) {
                return Array(b[i+4..<i+2+length]).map(Int.init)
            }
            i += 2 + length
        }
        return []
    }
    for opaque in [false, true] {
        let f = UIGraphicsImageRendererFormat()
        f.scale = 1
        f.opaque = opaque
        f.preferredRange = .standard
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: 96, height: 64), format: f)
        let draw: UIGraphicsImageRenderer.DrawingActions = { c in
            c.cgContext.setFillColor(red: 0.35, green: 0.65, blue: 0.55, alpha: 1)
            c.fill(CGRect(x: 0, y: 0, width: 32, height: 64))
            c.cgContext.setFillColor(red: 0.8, green: 0.2, blue: 0.4, alpha: 0.5)
            c.fill(CGRect(x: 32, y: 0, width: 32, height: 64))
        }
        for quality in [CGFloat(0), 0.5, 1] {
            let data = renderer.jpegData(withCompressionQuality: quality, actions: draw)
            let key = String(opaque) + "_" + String(Double(quality))
            r.record("frame_" + key, frame(data))
            if let im = UIImage(data: data) {
                r.record("info_" + key, info(im))
                r.record("pixels_" + key, pixels(im, [(16,32),(48,32),(80,32)]), as: .sample)
            } else { r.record("decode_" + key, false) }
        }
    }
}
