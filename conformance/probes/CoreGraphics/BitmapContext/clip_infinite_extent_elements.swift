// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_BitmapContext_clip_infinite_extent_elements(_ r: Recorder) {
    func coordinate(_ value: CGFloat) -> Any {
        if value.isNaN { return "nan" }
        if value == .infinity { return "+infinity" }
        if value == -.infinity { return "-infinity" }
        return Double(value)
    }
    func observe(_ path: CGPath?, key: String) {
        r.record(key + "_present", path != nil)
        guard let path = path else { return }
        var elements: [[String: Any]] = []
        path.applyWithBlock { pointer in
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
    }

    let transforms: [(String, CGAffineTransform)] = [
        ("identity", .identity),
        ("translation", CGAffineTransform(translationX: 3, y: 2)),
        ("scale", CGAffineTransform(scaleX: 1.5, y: 0.75))
    ]
    for width in [true, false] {
        for offset in [CGFloat(4), 7.25, 8] {
            let rect = width
                ? CGRect(x: 4, y: offset, width: CGFloat.infinity, height: 5)
                : CGRect(x: offset, y: 4, width: 5, height: CGFloat.infinity)
            let prefix = "\(width ? "width" : "height")_\(offset)"
            let immutable = CGPath(rect: rect, transform: nil)
            let mutable = CGMutablePath()
            mutable.addRect(rect)
            observe(immutable, key: prefix + "_immutable_default")
            observe(mutable, key: prefix + "_mutable_default")
            for (name, transform) in transforms {
                var explicitTransform = transform
                observe(CGPath(rect: rect, transform: &explicitTransform), key: prefix + "_" + name + "_immutable_builder")
                let transformedMutable = CGMutablePath()
                transformedMutable.addRect(rect, transform: transform)
                observe(transformedMutable, key: prefix + "_" + name + "_mutable_builder")
                for builder in ["context", "immutable", "mutable"] {
                    let c = CGContext(data: nil, width: 32, height: 32, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
                    c.concatenate(transform)
                    switch builder {
                    case "immutable": c.addPath(immutable)
                    case "mutable": c.addPath(mutable)
                    default: c.addRect(rect)
                    }
                    let key = prefix + "_" + name + "_" + builder
                    observe(c.path, key: key + "_user")
                    c.concatenate(c.ctm.inverted())
                    observe(c.path, key: key + "_device")
                }
            }
        }
    }
}
