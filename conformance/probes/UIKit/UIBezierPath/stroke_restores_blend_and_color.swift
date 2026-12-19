// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIBezierPath_stroke_restores_blend_and_color(_ r: Recorder) {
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
        UIColor(red: 0.2, green: 0.7, blue: 0.4, alpha: 0.5).setStroke()
        c.setBlendMode(.normal)
        c.setAlpha(0.75)
        c.setLineWidth(12)
        let p = UIBezierPath(rect: CGRect(x: 20, y: 30, width: 60, height: 50))
        p.lineWidth = 20
        p.stroke(with: .copy, alpha: 0.25)
        c.fill(CGRect(x: 105, y: 30, width: 30, height: 30))
        c.move(to: CGPoint(x: 105, y: 75))
        c.addLine(to: CGPoint(x: 135, y: 75))
        c.strokePath()
        _ = c
    }
    let bitmap = CGContext(data: nil, width: 160, height: 140, bitsPerComponent: 8,
                           bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
                           bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    bitmap.draw(image.cgImage!, in: CGRect(x: 0, y: 0, width: 160, height: 140))
    let bytes = bitmap.data!.assumingMemoryBound(to: UInt8.self)
    let points: [(Int, Int)] = [(50, 30), (50, 55), (115, 45), (115, 75), (10, 110)]
    let samples = points.map { x, y in
        let offset = y * bitmap.bytesPerRow + x * 4
        return (0..<4).map { Double(bytes[offset + $0]) / 255 }
    }
    r.record("pixels", samples, as: .sample)
    withExtendedLifetime(bitmap) {}
}
