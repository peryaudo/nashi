// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_run_drawing_actions(_ r: Recorder) {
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

    var events: [String] = []
    var first: UIGraphicsRendererContext?
    do {
        try renderer.runDrawingActions({ c in
            first = c
            events.append("draw")
            r.record("drawingCurrent", UIGraphicsGetCurrentContext() === c.cgContext)
            c.cgContext.setFillColor(red: 1, green: 0, blue: 0, alpha: 1)
            c.fill(CGRect(x: 20, y: 4, width: 12, height: 8))
        }, completionActions: { c in
            events.append("completion")
            r.record("same", first === c)
            r.record("completionCurrent", UIGraphicsGetCurrentContext() === c.cgContext)
            c.cgContext.setFillColor(red: 0, green: 1, blue: 0, alpha: 1)
            c.fill(CGRect(x: 3, y: 4, width: 12, height: 8))
            if let imageContext = c as? UIGraphicsImageRendererContext {
                let image = imageContext.currentImage
                r.record("completionSize", [Double(image.size.width), Double(image.size.height)])
                r.record("completionHasCGImage", image.cgImage != nil)
                if let cg = image.cgImage, cg.width > 50, cg.height > 40 {
                    r.record("completionPixels", pixels(image, [(18,14),(50,14),(50,40)]), as: .sample)
                }
            } else {
                r.record("completionImageContext", false)
            }
        })
        try renderer.runDrawingActions { _ in events.append("default") }
        r.record("threw", false)
    } catch { r.record("threw", true) }
    r.record("events", events)
}
