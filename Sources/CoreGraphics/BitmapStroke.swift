// SPDX-License-Identifier: Apache-2.0

// Stroking in a bitmap context: docs/spec/CoreGraphics/Stroke.md.
internal import NashiRuntime

extension CGContext {
    public func setStrokeColor(_ color: CGColor) {
        replaceStroke(paint(color, api: "CGContext.setStrokeColor(_:)"))
    }
    public func setStrokeColor(gray: CGFloat, alpha: CGFloat) {
        replaceStroke(paint(gray: gray, alpha: alpha))
    }
    public func setStrokeColor(red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat) {
        replaceStroke(paint(red: red, green: green, blue: blue, alpha: alpha,
                            api: "CGContext.setStrokeColor(red:green:blue:alpha:)"))
    }

    // Read by UIKit, whose renderer contexts stroke inside a rectangle.
    package var nashiLineWidth: CGFloat { state.lineWidth }

    // U2: a negative width is ignored.
    public func setLineWidth(_ width: CGFloat) {
        guard width.isFinite else { nashiUnimplemented("CGContext.setLineWidth(_:)") }
        guard width >= 0 else { return }
        state.lineWidth = width
    }
    public func setLineCap(_ cap: CGLineCap) {
        guard [CGLineCap.butt, .round, .square].contains(cap) else {
            nashiUnimplemented("CGContext.setLineCap(_:)")
        }
        state.lineCap = cap
    }
    public func setLineJoin(_ join: CGLineJoin) {
        guard [CGLineJoin.miter, .round, .bevel].contains(join) else {
            nashiUnimplemented("CGContext.setLineJoin(_:)")
        }
        state.lineJoin = join
    }
    public func setMiterLimit(_ limit: CGFloat) {
        guard limit.isFinite else { nashiUnimplemented("CGContext.setMiterLimit(_:)") }
        state.miterLimit = limit
    }
    // U23–U26: a pattern with a negative length, or without a positive one,
    // leaves the earlier pattern.
    public func setLineDash(phase: CGFloat, lengths: [CGFloat]) {
        guard !lengths.isEmpty else {
            state.dashLengths = []
            return
        }
        // An odd pattern repeats twice in one period, which must be finite too.
        guard phase.isFinite, lengths.allSatisfy({ $0.isFinite }),
              (lengths.reduce(0) { $0 + abs($1) } * 2).isFinite else {
            nashiUnimplemented("CGContext.setLineDash(phase:lengths:)")
        }
        guard lengths.allSatisfy({ $0 >= 0 }), lengths.contains(where: { $0 > 0 }) else { return }
        state.dashPhase = phase
        state.dashLengths = lengths
    }

    public func strokePath() {
        strokeCurrentPath(api: "CGContext.strokePath()")
    }
    public func stroke(_ rect: CGRect) {
        guard !rect.isNull else { return }
        strokeRectangle(rect, width: state.lineWidth, api: "CGContext.stroke(_:)")
    }
    // U2 and U43: a negative width strokes with the width of the state.
    public func stroke(_ rect: CGRect, width: CGFloat) {
        guard !rect.isNull else { return }
        guard width.isFinite else { nashiUnimplemented("CGContext.stroke(_:width:)") }
        strokeRectangle(rect, width: width < 0 ? state.lineWidth : width,
                        api: "CGContext.stroke(_:width:)")
    }
    public func strokeEllipse(in rect: CGRect) {
        guard !rect.isNull else { return }
        guard Self.isFinite(rect) else { nashiUnimplemented("CGContext.strokeEllipse(in:)") }
        beginPath()
        strokeUserPath(PathCore.ellipse(rect.standardized), width: state.lineWidth)
    }
    public func strokeLineSegments(between points: [CGPoint]) {
        beginPath()
        guard points.allSatisfy({ $0.x.isFinite && $0.y.isFinite }) else {
            nashiUnimplemented("CGContext.strokeLineSegments(between:)")
        }
        var path = PathCore()
        for index in stride(from: 1, to: points.count, by: 2) {
            path.elements += [.move(points[index - 1]), .line(points[index])]
        }
        strokeUserPath(path, width: state.lineWidth)
    }

    public func drawPath(using mode: CGPathDrawingMode) {
        let shape = currentPath
        switch mode {
        case .fill: fillPath(using: .winding)
        case .eoFill: fillPath(using: .evenOdd)
        case .stroke: strokeCurrentPath(api: "CGContext.drawPath(using:)")
        case .fillStroke, .eoFillStroke:
            draw(shape, rule: mode == .fillStroke ? .winding : .evenOdd, clear: false)
            strokeCurrentPath(api: "CGContext.drawPath(using:)")
        default: nashiUnimplemented("CGContext.drawPath(using:)")
        }
    }

    private static func isFinite(_ rect: CGRect) -> Bool {
        [rect.origin.x, rect.origin.y, rect.size.width, rect.size.height,
         rect.maxX, rect.maxY].allSatisfy { $0.isFinite }
    }

    // The current path is held in device space; the line's geometry follows
    // the user space in effect when it is painted (U32–U35).
    private func strokeCurrentPath(api: String) {
        var path = currentPath
        guard !path.elements.isEmpty || hasUnboundedPathRectangles else { return }
        guard validTransform, !hasUnboundedPathRectangles else { nashiUnimplemented(api) }
        if deviceTransform != .identity { path = path.applying(deviceTransform.inverted()) }
        beginPath()
        strokeUserPath(path, width: state.lineWidth)
    }

    // U31 and U42: a directly stroked rectangle starts at its lower right
    // corner and goes left.
    private func strokeRectangle(_ rect: CGRect, width: CGFloat, api: String) {
        guard Self.isFinite(rect) else { nashiUnimplemented(api) }
        beginPath()
        strokeUserPath(PathCore(elements: [
            .move(CGPoint(x: rect.maxX, y: rect.minY)),
            .line(CGPoint(x: rect.minX, y: rect.minY)),
            .line(CGPoint(x: rect.minX, y: rect.maxY)),
            .line(CGPoint(x: rect.maxX, y: rect.maxY)),
            .close
        ]), width: width)
    }

    private func strokeUserPath(_ path: PathCore, width: CGFloat) {
        guard finiteTransform else { nashiUnimplemented("CGContext stroking") }
        // An upper bound of the factor by which the CTM lengthens a distance.
        let scale = [deviceTransform.a, deviceTransform.b, deviceTransform.c, deviceTransform.d].reduce(0) { max($0, abs($1)) } * 2
        guard width > 0, scale > 0 else { return }
        let tolerance = 1 / (64 * scale)
        guard scale.isFinite, tolerance > 0 else { nashiUnimplemented("CGContext stroking") }
        let outline = path.strokedDashes(lengths: state.dashLengths, phase: state.dashPhase,
                                         width: width, cap: state.lineCap, join: state.lineJoin,
                                         miterLimit: state.miterLimit, tolerance: tolerance)
        draw(outline.applying(deviceTransform), rule: .winding, clear: false, pathFill: false,
             paint: state.stroke, stroked: true)
    }
}
