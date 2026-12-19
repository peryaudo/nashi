// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_cobalt_badger_atoll(_ r: Recorder) {
    let format = UIGraphicsImageRendererFormat()
    format.scale = 3
    format.opaque = false
    format.preferredRange = .standard
    let renderer = UIGraphicsImageRenderer(size: CGSize(width: 30, height: 24), format: format)
    let image = renderer.image { context in
        let cg = context.cgContext
        cg.setFillColor(red: 1, green: 0, blue: 0, alpha: 1)
        cg.fill(CGRect(x: 0, y: 0, width: 30, height: 24))
        cg.clip(to: CGRect(x: 5, y: 4, width: 20, height: 16))
        cg.setAlpha(0.25)
        cg.setBlendMode(.normal)
        cg.setFillColor(red: 0, green: 1, blue: 0, alpha: 1)
        context.fill(CGRect(x: 2, y: 6, width: 12, height: 8), blendMode: .multiply)
        let clip = cg.boundingBoxOfClipPath
        r.record("clip", [Double(clip.origin.x), Double(clip.origin.y),
                          Double(clip.width), Double(clip.height)])
        cg.fill(CGRect(x: 18, y: 6, width: 10, height: 8))
    }
    guard let cg = image.cgImage,
          let space = CGColorSpace(name: CGColorSpace.sRGB),
          let bitmap = CGContext(data: nil, width: cg.width, height: cg.height,
                                 bitsPerComponent: 8, bytesPerRow: 0, space: space,
                                 bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
          let data = bitmap.data else { return }
    bitmap.interpolationQuality = .none
    bitmap.setBlendMode(.copy)
    bitmap.draw(cg, in: CGRect(x: 0, y: 0, width: cg.width, height: cg.height))
    let bytes = data.assumingMemoryBound(to: UInt8.self)
    let points = [(10, 30), (27, 30), (63, 30), (81, 30), (45, 54)]
    let samples = points.map { x, y in
        let offset = y * bitmap.bytesPerRow + x * 4
        return (0..<4).map { Double(bytes[offset + $0]) / 255 }
    }
    withExtendedLifetime(bitmap) {}
    r.record("pixels", samples, as: .sample)
}
