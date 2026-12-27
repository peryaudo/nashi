// SPDX-License-Identifier: Apache-2.0

// The pixels of a filled or stroked path: docs/spec/SwiftUI/Shapes.md, "Drawing".
import Foundation
import CoreGraphics
internal import NashiRuntime

internal enum ShapeOperation: Equatable {
    case fill(FillStyle)
    case stroke(StrokeStyle)

    var api: String {
        switch self {
        case .fill: "Shape.fill(_:style:)"
        case .stroke: "Shape.stroke(_:style:)"
        }
    }
}

extension Path {
    /// The path mirrored within a frame of this width (Shapes D16).
    func mirrored(width: CGFloat) -> Path {
        func flip(_ p: CGPoint) -> CGPoint { CGPoint(x: width - p.x, y: p.y) }
        var result = Path()
        result.elements = elements.map {
            switch $0 {
            case .move(let p): .move(to: flip(p))
            case .line(let p): .line(to: flip(p))
            case .quadCurve(let p, let c): .quadCurve(to: flip(p), control: flip(c))
            case .curve(let p, let a, let b): .curve(to: flip(p), control1: flip(a), control2: flip(b))
            case .closeSubpath: .closeSubpath
            }
        }
        result.representation = elements.isEmpty ? .empty : .elements
        return result
    }

    private var allPoints: [CGPoint] {
        elements.flatMap { element -> [CGPoint] in
            switch element {
            case .move(let p), .line(let p): [p]
            case .quadCurve(let p, let c): [p, c]
            case .curve(let p, let a, let b): [p, a, b]
            case .closeSubpath: []
            }
        }
    }

    /// The rectangle of a path that is one unrotated rectangle.
    var soleRectangle: CGRect? {
        guard representation == .rectangle, elements.count == 5 else { return nil }
        let points = allPoints
        let xs = points.map(\.x), ys = points.map(\.y)
        return CGRect(x: xs.min()!, y: ys.min()!, width: xs.max()! - xs.min()!, height: ys.max()! - ys.min()!)
    }

    /// The edges of a rectangle that holds everything the operation paints.
    func paintedEdges(_ operation: ShapeOperation) -> (minX: CGFloat, minY: CGFloat, maxX: CGFloat, maxY: CGFloat)? {
        var minX = CGFloat.infinity, minY = CGFloat.infinity
        var maxX = -CGFloat.infinity, maxY = -CGFloat.infinity
        func include(_ p: CGPoint) {
            guard p.x.isFinite, p.y.isFinite else { nashiUnimplemented(operation.api) }
            minX = min(minX, p.x)
            minY = min(minY, p.y)
            maxX = max(maxX, p.x)
            maxY = max(maxY, p.y)
        }
        for element in elements {
            switch element {
            case .move(let point), .line(let point):
                include(point)
            case .quadCurve(let end, let control):
                include(end)
                include(control)
            case .curve(let end, let first, let second):
                include(end)
                include(first)
                include(second)
            case .closeSubpath:
                break
            }
        }
        guard minX.isFinite else { return nil }
        var reach: CGFloat = 0
        if case .stroke(let style) = operation {
            guard style.lineWidth.isFinite, style.lineWidth >= 0, style.miterLimit.isFinite else {
                nashiUnimplemented(operation.api)
            }
            guard style.lineWidth > 0 else { return nil }
            // A square cap reaches √2 half widths, a miter join its limit.
            reach = style.lineWidth / 2 * max(1.5, style.lineJoin == .miter ? style.miterLimit : 1)
        }
        return (minX - reach, minY - reach, maxX + reach, maxY + reach)
    }

    /// An image of `region`, in the path's coordinates, with `scale` pixels per point.
    func image(_ operation: ShapeOperation, color: CGColor, region: CGRect, scale: CGFloat) -> CGImage? {
        let width = Int((region.width * scale).rounded()), height = Int((region.height * scale).rounded())
        guard width > 0, height > 0 else { return nil }
        guard let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
                                      space: CGColorSpaceCreateDeviceRGB(),
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else {
            nashiUnimplemented(operation.api)
        }
        context.translateBy(x: 0, y: CGFloat(height))
        context.scaleBy(x: scale, y: -scale)
        context.translateBy(x: -region.minX, y: -region.minY)
        for element in elements {
            switch element {
            case .move(let p): context.move(to: p)
            case .line(let p): context.addLine(to: p)
            case .quadCurve(let p, let c): context.addQuadCurve(to: p, control: c)
            case .curve(let p, let a, let b): context.addCurve(to: p, control1: a, control2: b)
            case .closeSubpath: context.closePath()
            }
        }
        switch operation {
        case .fill(let style):
            context.setShouldAntialias(style.isAntialiased)
            context.setFillColor(color)
            context.fillPath(using: style.isEOFilled ? .evenOdd : .winding)
        case .stroke(let style):
            context.setStrokeColor(color)
            context.setLineWidth(style.lineWidth)
            context.setLineCap(style.lineCap)
            context.setLineJoin(style.lineJoin)
            context.setMiterLimit(style.miterLimit)
            context.takeShapeStroke(of: self, style: style)
            context.strokePath()
        }
        return context.makeImage()
    }
}
