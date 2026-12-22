// SPDX-License-Identifier: Apache-2.0

// UIBezierPath over CGPath (docs/spec/UIKit/UIBezierPath.md).
import Foundation
import CoreGraphics
internal import NashiRuntime

@frozen
public struct UIRectCorner: OptionSet, Sendable, BitwiseCopyable {
    public let rawValue: UInt
    public init(rawValue: UInt) { self.rawValue = rawValue }

    public static var topLeft: UIRectCorner { UIRectCorner(rawValue: 1) }
    public static var topRight: UIRectCorner { UIRectCorner(rawValue: 2) }
    public static var bottomLeft: UIRectCorner { UIRectCorner(rawValue: 4) }
    public static var bottomRight: UIRectCorner { UIRectCorner(rawValue: 8) }
    public static var allCorners: UIRectCorner { UIRectCorner(rawValue: .max) }
}

@objc(UIBezierPath)
open class UIBezierPath: NSObject, NSCopying, NSSecureCoding {
    private var path = CGMutablePath()
    private var dash: [CGFloat] = []
    private var dashPhase: CGFloat = 0

    open var lineWidth: CGFloat = 1
    open var lineCapStyle: CGLineCap = .butt
    open var lineJoinStyle: CGLineJoin = .miter
    open var miterLimit: CGFloat = 10
    open var flatness: CGFloat = 0.6
    open var usesEvenOddFillRule = false

    public override init() { super.init() }

    public convenience init(rect: CGRect) {
        self.init()
        // The path's own initializer keeps a null rectangle's infinities, which a transform would not.
        cgPath = CGPath(rect: rect, transform: nil)
    }

    public convenience init(ovalIn rect: CGRect) {
        self.init()
        path.addEllipse(in: rect)
    }

    public convenience init(roundedRect rect: CGRect, cornerRadius: CGFloat) {
        self.init()
        path.addContinuousRoundedRect(rect, corners: .allCorners, radius: cornerRadius)
    }

    // Only the width of the radii shapes the corners (memo Q8).
    public convenience init(roundedRect rect: CGRect, byRoundingCorners corners: UIRectCorner, cornerRadii: CGSize) {
        self.init()
        path.addContinuousRoundedRect(rect, corners: corners, radius: cornerRadii.width)
    }

    public convenience init(arcCenter center: CGPoint, radius: CGFloat, startAngle: CGFloat, endAngle: CGFloat,
                            clockwise: Bool) {
        self.init()
        addArc(withCenter: center, radius: radius, startAngle: startAngle, endAngle: endAngle, clockwise: clockwise)
    }

    public convenience init(cgPath CGPath: CGPath) {
        self.init()
        cgPath = CGPath
    }

    public required init?(coder: NSCoder) { nashiUnimplemented("UIBezierPath.init(coder:)") }
    public class var supportsSecureCoding: Bool { nashiUnimplemented("UIBezierPath.supportsSecureCoding") }
    open func encode(with coder: NSCoder) { nashiUnimplemented("UIBezierPath.encode(with:)") }

    open func copy(with zone: NSZone? = nil) -> Any {
        let result = UIBezierPath()
        result.cgPath = path
        result.lineWidth = lineWidth
        result.lineCapStyle = lineCapStyle
        result.lineJoinStyle = lineJoinStyle
        result.miterLimit = miterLimit
        result.flatness = flatness
        result.usesEvenOddFillRule = usesEvenOddFillRule
        result.dash = dash
        result.dashPhase = dashPhase
        return result
    }

    // The hash stays NSObject's: equal paths hash apart (memo Q26).
    open override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? UIBezierPath else { return false }
        return path == other.path && lineWidth == other.lineWidth && lineCapStyle == other.lineCapStyle
            && lineJoinStyle == other.lineJoinStyle && miterLimit == other.miterLimit && flatness == other.flatness
            && usesEvenOddFillRule == other.usesEvenOddFillRule && dash == other.dash && dashPhase == other.dashPhase
    }

    open var cgPath: CGPath {
        get { path.mutableCopy()! }
        set { path = newValue.mutableCopy()! }
    }

    open var currentPoint: CGPoint { path.currentPoint }
    open var isEmpty: Bool { path.isEmpty }
    open var bounds: CGRect { path.boundingBoxOfPath }

    open func contains(_ point: CGPoint) -> Bool { path.contains(point, using: fillRule) }

    open func move(to point: CGPoint) { path.move(to: point) }
    open func addLine(to point: CGPoint) { path.addLine(to: point) }
    open func addCurve(to endPoint: CGPoint, controlPoint1: CGPoint, controlPoint2: CGPoint) {
        path.addCurve(to: endPoint, control1: controlPoint1, control2: controlPoint2)
    }
    open func addQuadCurve(to endPoint: CGPoint, controlPoint: CGPoint) {
        path.addQuadCurve(to: endPoint, control: controlPoint)
    }
    // Core Graphics names its direction with the y axis upward, UIKit with it downward.
    open func addArc(withCenter center: CGPoint, radius: CGFloat, startAngle: CGFloat, endAngle: CGFloat,
                     clockwise: Bool) {
        path.addArc(center: center, radius: radius, startAngle: startAngle, endAngle: endAngle, clockwise: !clockwise)
    }
    open func close() { path.closeSubpath() }
    open func removeAllPoints() { path = CGMutablePath() }
    open func append(_ bezierPath: UIBezierPath) { path.addPath(bezierPath.path) }

    open func apply(_ transform: CGAffineTransform) {
        var transform = transform
        path = path.mutableCopy(using: &transform)!
    }

    open func reversing() -> UIBezierPath {
        let result = UIBezierPath()
        result.path = path.reversedSubpaths()
        return result
    }

    open func setLineDash(_ pattern: UnsafePointer<CGFloat>?, count: Int, phase: CGFloat) {
        if count == 0 {
            dash = []
            dashPhase = 0
            return
        }
        guard count > 0, let pattern else { nashiUnimplemented("UIBezierPath.setLineDash(_:count:phase:)") }
        dash = Array(UnsafeBufferPointer(start: pattern, count: count))
        dashPhase = phase
    }

    open func getLineDash(_ pattern: UnsafeMutablePointer<CGFloat>?, count: UnsafeMutablePointer<Int>?,
                          phase: UnsafeMutablePointer<CGFloat>?) {
        if let pattern {
            for (index, length) in dash.enumerated() { pattern[index] = length }
        }
        count?.pointee = dash.count
        phase?.pointee = dashPhase
    }

    private var fillRule: CGPathFillRule { usesEvenOddFillRule ? .evenOdd : .winding }

    // Drawing goes to the current context; without one it returns (memo Q52).
    private func draw(_ body: (CGContext) -> Void) {
        guard let context = UIGraphicsGetCurrentContext() else { return }
        context.saveGState()
        defer { context.restoreGState() }
        body(context)
    }

    private func fill(in context: CGContext) {
        context.addPath(path)
        context.fillPath(using: fillRule)
    }

    open func fill() { draw { fill(in: $0) } }

    open func fill(with blendMode: CGBlendMode, alpha: CGFloat) {
        draw { context in
            context.setBlendMode(blendMode)
            context.setAlpha(alpha)
            fill(in: context)
        }
    }

    // The path's line attributes take the place of the context's, but a path
    // without a dash keeps the context's (memo Q43, Q44).
    private func stroke(in context: CGContext) {
        if lineWidth < 0 { return }
        context.setLineWidth(lineWidth)
        context.setLineCap(lineCapStyle)
        context.setLineJoin(lineJoinStyle)
        context.setMiterLimit(miterLimit)
        if !dash.isEmpty { context.setLineDash(phase: dashPhase, lengths: dash) }
        context.addPath(path)
        context.strokePath()
    }

    open func stroke() { draw { stroke(in: $0) } }

    open func stroke(with blendMode: CGBlendMode, alpha: CGFloat) {
        draw { context in
            context.setBlendMode(blendMode)
            context.setAlpha(alpha)
            stroke(in: context)
        }
    }

    open func addClip() {
        guard let context = UIGraphicsGetCurrentContext() else { return }
        context.addPath(path)
        context.clip(using: fillRule)
    }
}

private extension CGPath {
    // Each subpath that begins with a move is reversed by itself, in place (memo Q22, Q23).
    // Walking backwards, a close element has no point, so a segment that follows one ends at zero.
    func reversedSubpaths() -> CGMutablePath {
        var subpaths: [[(type: CGPathElementType, points: [CGPoint])]] = []
        applyWithBlock { pointer in
            let element = pointer.pointee
            let count: Int
            switch element.type {
            case .moveToPoint, .addLineToPoint: count = 1
            case .addQuadCurveToPoint: count = 2
            case .addCurveToPoint: count = 3
            case .closeSubpath: count = 0
            @unknown default: nashiUnimplemented("UIBezierPath.reversing()")
            }
            if element.type == .moveToPoint || subpaths.isEmpty { subpaths.append([]) }
            subpaths[subpaths.count - 1].append((element.type, (0..<count).map { element.points[$0] }))
        }
        let result = CGMutablePath()
        for elements in subpaths {
            var needsMove = true
            var closes = false
            for index in elements.indices.reversed() {
                let (type, points) = elements[index]
                if type == .closeSubpath {
                    if closes { result.closeSubpath() }
                    closes = true
                    needsMove = true
                    continue
                }
                if needsMove {
                    result.move(to: points[points.count - 1])
                    needsMove = false
                }
                if type == .moveToPoint { break }
                let end = elements[index - 1].points.last ?? .zero
                switch type {
                case .addLineToPoint: result.addLine(to: end)
                case .addQuadCurveToPoint: result.addQuadCurve(to: end, control: points[0])
                default: result.addCurve(to: end, control1: points[1], control2: points[0])
                }
            }
            if closes { result.closeSubpath() }
        }
        return result
    }
}
