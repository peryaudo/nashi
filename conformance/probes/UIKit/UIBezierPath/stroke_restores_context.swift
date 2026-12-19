// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIBezierPath_stroke_restores_context(_ r: Recorder) {
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    format.opaque = false
    format.preferredRange = .standard
    let renderer = UIGraphicsImageRenderer(size: CGSize(width: 160, height: 140), format: format)
    let image = renderer.image { context in
        let c = context.cgContext
        UIColor(red: 0.8, green: 0.3, blue: 0.1, alpha: 1).setFill()
        UIColor(red: 0.2, green: 0.7, blue: 0.4, alpha: 1).setStroke()
        let p = UIBezierPath()
        p.move(to: CGPoint(x: 30, y: 40))
        p.addLine(to: CGPoint(x: 90, y: 40))
        p.lineWidth = 20
        c.setLineWidth(12)
        c.setLineDash(phase: 0, lengths: [20, 10])
        p.stroke()
        c.move(to: CGPoint(x: 30, y: 110))
        c.addLine(to: CGPoint(x: 130, y: 110))
        c.strokePath()
        _ = c
    }
    let bitmap = CGContext(data: nil, width: 160, height: 140, bitsPerComponent: 8,
                           bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
                           bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    bitmap.draw(image.cgImage!, in: CGRect(x: 0, y: 0, width: 160, height: 140))
    let bytes = bitmap.data!.assumingMemoryBound(to: UInt8.self)
    let points: [(Int, Int)] = [(35, 110), (55, 110), (65, 110), (35, 118), (20, 100)]
    let samples = points.map { x, y in
        let offset = y * bitmap.bytesPerRow + x * 4
        return (0..<4).map { Double(bytes[offset + $0]) / 255 }
    }
    r.record("pixels", samples, as: .sample)
    withExtendedLifetime(bitmap) {}
}
