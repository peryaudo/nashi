// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIBezierPath_fill_blend_normal_neg0_5_0_5(_ r: Recorder) {
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    format.opaque = false
    format.preferredRange = .standard
    let renderer = UIGraphicsImageRenderer(size: CGSize(width: 160, height: 140), format: format)
    let image = renderer.image { context in
        let c = context.cgContext
        UIColor(red: 0.8, green: 0.3, blue: 0.1, alpha: 1).setFill()
        UIColor(red: 0.2, green: 0.7, blue: 0.4, alpha: 1).setStroke()
        UIColor(red: 0.1, green: 0.3, blue: 0.8, alpha: 1).setFill()
        c.fill(CGRect(x: 0, y: 0, width: 160, height: 140))
        UIColor(red: 0.8, green: 0.3, blue: 0.1, alpha: 0.5).setFill()
        let p = UIBezierPath(rect: CGRect(x: 20, y: 30, width: 80, height: 60))
        p.fill(with: .normal, alpha: -0.5)
        _ = c
    }
    let bitmap = CGContext(data: nil, width: 160, height: 140, bitsPerComponent: 8,
                           bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
                           bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    bitmap.draw(image.cgImage!, in: CGRect(x: 0, y: 0, width: 160, height: 140))
    let bytes = bitmap.data!.assumingMemoryBound(to: UInt8.self)
    let points: [(Int, Int)] = [(30, 40), (55, 55), (10, 35), (110, 100)]
    let samples = points.map { x, y in
        let offset = y * bitmap.bytesPerRow + x * 4
        return (0..<4).map { Double(bytes[offset + $0]) / 255 }
    }
    r.record("pixels", samples, as: .sample)
    withExtendedLifetime(bitmap) {}
}
