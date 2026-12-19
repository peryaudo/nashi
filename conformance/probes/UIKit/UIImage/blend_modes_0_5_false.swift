// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_blend_modes_0_5_false(_ r: Recorder) {
    func bitmap(_ w: Int = 40, _ h: Int = 24, _ translucent: Bool = false) -> CGImage {
        let colors: [[UInt8]] = [[210, 60, 20, 255], [30, 180, 90, 255], [40, 70, 220, 255],
                                 translucent ? [90, 50, 10, 128] : [180, 100, 20, 255]]
        var bytes = [UInt8]()
        for y in 0..<h {
            for x in 0..<w { bytes += colors[(y < h/2 ? 0 : 2) + (x < w/2 ? 0 : 1)] }
        }
        return CGImage(width: w, height: h, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: w*4,
                       space: CGColorSpace(name: CGColorSpace.sRGB)!,
                       bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                       provider: CGDataProvider(data: Data(bytes) as CFData)!, decode: nil,
                       shouldInterpolate: false, intent: .defaultIntent)!
    }
    func canvas(_ w: CGFloat, _ h: CGFloat, _ scale: CGFloat = 1, _ draw: (CGContext) -> Void) -> UIImage {
        let f = UIGraphicsImageRendererFormat()
        f.scale = scale
        f.opaque = false
        f.preferredRange = .standard
        return UIGraphicsImageRenderer(size: CGSize(width: w, height: h), format: f).image { draw($0.cgContext) }
    }
    func pixels(_ image: UIImage, _ points: [(Int, Int)]) -> [[Double]] {
        guard let cg = image.cgImage,
              let c = CGContext(data: nil, width: cg.width, height: cg.height, bitsPerComponent: 8,
                                bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue), let data = c.data else { return [] }
        c.interpolationQuality = .none
        c.setBlendMode(.copy)
        c.draw(cg, in: CGRect(x: 0, y: 0, width: cg.width, height: cg.height))
        let bytes = data.assumingMemoryBound(to: UInt8.self)
        let result = points.map { x, y in
            (0..<4).map { Double(bytes[y*c.bytesPerRow+x*4+$0])/255 }
        }
        withExtendedLifetime(c) {}
        return result
    }
    let image = UIImage(cgImage: bitmap(40,24,false))
    let rect = CGRect(x: 8,y: 8,width: 40,height: 24)
    for raw in 0..<28 {
     guard let mode = CGBlendMode(rawValue: Int32(raw)) else { continue }
     for backdrop: CGFloat in [1,0.5] {
      func render(_ ui: Bool) -> UIImage {
       canvas(56,40) { c in
        c.setFillColor(red: 0.3,green: 0.6,blue: 0.8,alpha: backdrop)
        c.fill(CGRect(x: 0,y: 0,width: 56,height: 40))
        if ui { image.draw(in: rect, blendMode: mode, alpha: 0.5) }
        else {
         c.translateBy(x: 0,y: 40)
         c.scaleBy(x: 1,y: -1)
         c.setBlendMode(mode)
         c.setAlpha(0.5)
         c.draw(image.cgImage!, in: rect)
        }
       }
      }
      let points = [(18,14),(38,26),(4,4)]
      let a = pixels(render(true), points), b = pixels(render(false), points)
      r.record("ui_\(raw)_\(backdrop)", a, as: .sample)
      r.record("cg_\(raw)_\(backdrop)", b, as: .sample)
     }
    }
}
