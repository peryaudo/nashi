// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_stack_stroke_colors(_ r: Recorder) {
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
    let f = UIGraphicsImageRendererFormat()
    f.scale = 2
    f.opaque = false
    f.preferredRange = .standard
    let renderer = UIGraphicsImageRenderer(bounds: CGRect(x: 0, y: 0, width: 40, height: 30), format: f)

    let plain = CGContext(data: nil, width: 40, height: 30, bitsPerComponent: 8,
                          bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                          bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    let im = renderer.image { c in
        UIColor(red: 1, green: 0, blue: 0, alpha: 1).setStroke()
        c.cgContext.setLineWidth(4)
        c.stroke(CGRect(x: 4, y: 4, width: 12, height: 12))
        UIGraphicsPushContext(plain)
        UIColor(red: 0, green: 1, blue: 0, alpha: 1).setStroke()
        plain.setLineWidth(4)
        plain.stroke(CGRect(x: 8, y: 7, width: 16, height: 16))
        UIGraphicsPopContext()
        r.record("restored", UIGraphicsGetCurrentContext() === c.cgContext)
        c.stroke(CGRect(x: 22, y: 4, width: 12, height: 12))
    }
    let bytes = plain.data!.assumingMemoryBound(to: UInt8.self)
    let points = [(8,15),(16,15),(35,15)]
    let plainSamples = points.map { x, row in
        let offset = row * plain.bytesPerRow + x * 4
        return (0..<4).map { Double(bytes[offset + $0]) / 255 }
    }
    r.record("plain", plainSamples, as: .sample)
    withExtendedLifetime(plain) {}
    r.record("renderer", pixels(im, [(10,20),(46,20),(20,20),(56,20)]), as: .sample)
}
