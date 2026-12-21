// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_BitmapContext_clip_infinite_extent_construction(_ r: Recorder) {
    let size = 32
    func context() -> CGContext {
        CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    }
    func coordinate(_ value: CGFloat) -> Any {
        if value.isNaN { return "nan" }
        if value == .infinity { return "+infinity" }
        if value == -.infinity { return "-infinity" }
        return Double(value)
    }
    func observe(_ c: CGContext, key: String) {
        let path = c.path
        r.record(key + "_present", path != nil)
        var elements: [[String: Any]] = []
        path?.applyWithBlock { pointer in
            let element = pointer.pointee
            let count: Int
            switch element.type {
            case .moveToPoint, .addLineToPoint: count = 1
            case .addQuadCurveToPoint: count = 2
            case .addCurveToPoint: count = 3
            case .closeSubpath: count = 0
            @unknown default: count = 0
            }
            let points = (0..<count).map { index in
                let point = element.points[index]
                return [coordinate(point.x), coordinate(point.y)]
            }
            elements.append(["type": Int(element.type.rawValue), "points": points])
        }
        r.record(key + "_elements", elements)
        c.clip()
        let bounds = c.boundingBoxOfClipPath
        r.record(key + "_bounds", [Double(bounds.origin.x), Double(bounds.origin.y), Double(bounds.size.width), Double(bounds.size.height)])
        c.setFillColor(red: 1, green: 1, blue: 1, alpha: 1)
        c.fill(CGRect(x: 0, y: 0, width: size, height: size))
        let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
        let coverage = (0..<size).map { row in
            (0..<size).map { column in
                Int(bytes[row * c.bytesPerRow + column * 4 + 3])
            }
        }
        r.record(key + "_coverage", coverage)
        withExtendedLifetime(c) {}
    }
    let transforms: [(String, CGAffineTransform)] = [
        ("identity", .identity),
        ("translation", CGAffineTransform(translationX: 3, y: 2)),
        ("scale", CGAffineTransform(scaleX: 1.5, y: 0.75))
    ]
    for infiniteWidth in [true, false] {
        for offset in [CGFloat(4), 7.25, 8] {
            let rect = infiniteWidth
                ? CGRect(x: 4, y: offset, width: CGFloat.infinity, height: 5)
                : CGRect(x: offset, y: 4, width: 5, height: CGFloat.infinity)
            for (name, transform) in transforms {
                let prefix = "\(infiniteWidth ? "width" : "height")_\(offset)_\(name)"
                var t = transform
                let immutable = CGPath(rect: rect, transform: &t)
                let mutable = CGMutablePath()
                mutable.addRect(rect, transform: transform)
                for (builder, path) in [("immutable", immutable), ("mutable", mutable as CGPath)] {
                    let c = context()
                    c.addPath(path)
                    observe(c, key: prefix + "_explicit_" + builder)
                }
                for builder in ["context", "immutable", "mutable"] {
                    let source = context()
                    source.concatenate(transform)
                    switch builder {
                    case "immutable": source.addPath(CGPath(rect: rect, transform: nil))
                    case "mutable":
                        let path = CGMutablePath()
                        path.addRect(rect)
                        source.addPath(path)
                    default: source.addRect(rect)
                    }
                    source.concatenate(source.ctm.inverted())
                    let copied = context()
                    if let path = source.path?.copy() {
                        copied.addPath(path)
                    }
                    observe(source, key: prefix + "_context_" + builder)
                    observe(copied, key: prefix + "_copied_" + builder)
                }
            }
        }
    }
}
