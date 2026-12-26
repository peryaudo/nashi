// SPDX-License-Identifier: Apache-2.0

import Foundation
import CoreGraphics

// Internal Swift ABI entry points defined in CoreGraphics/PathCore.swift.
@_silgen_name("_NashiSwiftUIPathBounds")
private func nashiSwiftUIPathBounds(_ commands: [(UInt8, [CGPoint])]) -> CGRect

@_silgen_name("_NashiSwiftUIPathContains")
private func nashiSwiftUIPathContains(_ commands: [(UInt8, [CGPoint])], _ point: CGPoint, _ evenOdd: Bool) -> Bool

extension Path {
    var geometryCommands: [(UInt8, [CGPoint])] {
        elements.map {
            switch $0 {
            case .move(let p): (0, [p])
            case .line(let p): (1, [p])
            case .quadCurve(let p, let c): (2, [c, p])
            case .curve(let p, let a, let b): (3, [a, b, p])
            case .closeSubpath: (4, [])
            }
        }
    }

    public var boundingRect: CGRect {
        if let box = rectangleBounds ?? roundedBounds { return box }
        // A curve that is a path's first element is measured from (0, 1.875), whatever the curve
        // (curve_empty_path, quad_empty_path).
        if case .move = elements.first { return nashiSwiftUIPathBounds(geometryCommands) }
        return nashiSwiftUIPathBounds(elements.isEmpty ? [] : [(0, [CGPoint(x: 0, y: 1.875)])] + geometryCommands)
    }

    internal func containsForHitTesting(_ point: CGPoint, evenOdd: Bool) -> Bool {
        kindContainment(point, evenOdd: evenOdd) ?? nashiSwiftUIPathContains(geometryCommands, point, evenOdd)
    }

    public var currentPoint: CGPoint? {
        if let rectangleBounds { return rectangleBounds.origin }
        // Nor has a path that begins with a curve a current point (curve_empty_path).
        guard case .move = elements.first, !startsNowhere else { return nil }
        var start: CGPoint?
        var current: CGPoint?
        for element in elements {
            switch element {
            case .move(let p):
                // The corner of a null rectangle starts no subpath to return to (rects_degenerate).
                if p.x != .infinity || p.y != .infinity { start = p }
                current = p
            case .line(let p), .quadCurve(let p, _), .curve(let p, _, _): current = p
            case .closeSubpath: current = start
            }
        }
        if representation == .degenerateRounded { return boundingRect.origin }
        return current
    }

    public var description: String {
        func point(_ p: CGPoint) -> String {
            String(format: "%g %g", Double(p.x), Double(p.y))
        }
        if elements.isEmpty { return "inf inf m inf inf l inf inf l inf inf l h" }
        return elements.map {
            switch $0 {
            case .move(let p): return point(p) + " m"
            case .line(let p): return point(p) + " l"
            case .quadCurve(let p, let c): return point(c) + " " + point(p) + " q"
            case .curve(let p, let a, let b): return point(a) + " " + point(b) + " " + point(p) + " c"
            case .closeSubpath: return "h"
            }
        }.joined(separator: " ")
    }

    public init?(_ description: String) {
        self.init()
        var numbers: [CGFloat] = []
        for token in description.split(whereSeparator: { $0.isWhitespace }) {
            if let number = Double(token), number.isFinite {
                numbers.append(CGFloat(number))
                guard numbers.count <= 6 else { return nil }
                continue
            }
            func point(_ index: Int) -> CGPoint {
                CGPoint(x: numbers[index], y: numbers[index + 1])
            }
            switch (token, numbers.count) {
            case ("m", 2): elements.append(.move(to: point(0)))
            case ("l", 2):
                if !elements.isEmpty { elements.append(.line(to: point(0))) }
            case ("q", 4):
                if !elements.isEmpty { elements.append(.quadCurve(to: point(2), control: point(0))) }
            case ("c", 6):
                if !elements.isEmpty { elements.append(.curve(to: point(4), control1: point(0), control2: point(2))) }
            case ("h", 0):
                if !elements.isEmpty { elements.append(.closeSubpath) }
            default: return nil
            }
            numbers.removeAll()
        }
        guard numbers.isEmpty else { return nil }
        if !elements.isEmpty { representation = .elements }
    }

    public mutating func addRoundedRect(in rect: CGRect, cornerSize: CGSize,
                                        style: RoundedCornerStyle = .continuous,
                                        transform: CGAffineTransform = .identity) {
        guard !rect.isNull else { return }
        // Axis-aligned scaling limits the scaled corners in the transformed rectangle.
        if transform.b == 0 && transform.c == 0 && transform.a != 0 && transform.d != 0 &&
            transform != .identity {
            addRoundedRect(in: rect.applying(transform),
                           cornerSize: CGSize(width: cornerSize.width * abs(transform.a),
                                              height: cornerSize.height * abs(transform.d)),
                           style: style)
            return
        }
        let continuous = style == .continuous
        let limit = min(rect.width, rect.height) / 2
        let rx = min(max(0, cornerSize.width), limit)
        let ry = min(max(0, cornerSize.height), limit)
        rectangleBounds = nil
        roundedBounds = elements.isEmpty ? rect.applying(transform) : nil
        let drawnCorners = continuous && elements.isEmpty && transform == .identity && rx > 0 && ry > 0 &&
            [rect.minX, rect.minY, rect.width, rect.height].allSatisfy(\.isFinite)
        continuousCorners = drawnCorners ? ContinuousCorners(rect: rect.standardized, radii: CGSize(width: rx, height: ry)) : nil
        representation = elements.isEmpty ? (rx == 0 || ry == 0 ? .degenerateRounded : .rounded) : .elements
        // Normalized corner coordinates from continuous_small and rounded_circular.
        let extent: CGFloat = continuous ? 1.52866495 : 1
        let k: CGFloat = 0.5522847498307936
        let offsets: [(CGFloat, CGFloat)]
        if rx == 0 && ry == 0 {
            offsets = [(0, 0)]
        } else if continuous {
            offsets = [
                (0, extent), (0, 1.08849), (0, 0.868407),
                (0.0749114, 0.631494), (0.16906, 0.372824), (0.372824, 0.16906),
                (0.631494, 0.0749114), (0.868407, 0), (1.08849, 0), (extent, 0)
            ]
        } else {
            offsets = [(0, 1), (0, 1-k), (1-k, 0), (1, 0)]
        }
        func coordinate(_ factor: CGFloat, radius: CGFloat, halfSide: CGFloat) -> CGFloat {
            let excess = max(0, extent * radius - halfSide)
            guard continuous, excess > 0 else { return min(factor * radius, halfSide) }
            switch factor {
            case extent: return halfSide
            case 1.08849: return factor * radius - excess * ((1.08849 - 0.96) / (extent - 1))
            case 0.868407: return factor * radius - excess * ((0.868407 - 0.82) / (extent - 1))
            default: return factor * radius
            }
        }
        let corners = [
            CGPoint(x: rect.maxX, y: rect.maxY), CGPoint(x: rect.minX, y: rect.maxY),
            CGPoint(x: rect.minX, y: rect.minY), CGPoint(x: rect.maxX, y: rect.minY)
        ]
        elements.append(.move(to: CGPoint(x: rect.maxX, y: rect.midY).applying(transform)))
        for (index, corner) in corners.enumerated() {
            let points = offsets.map { u, v -> CGPoint in
                let x = coordinate(index % 2 == 0 ? u : v, radius: rx, halfSide: rect.width / 2)
                let y = coordinate(index % 2 == 0 ? v : u, radius: ry, halfSide: rect.height / 2)
                return CGPoint(x: corner.x + (index == 0 || index == 3 ? -x : x),
                               y: corner.y + (index < 2 ? -y : y)).applying(transform)
            }
            elements.append(.line(to: points[0]))
            for i in stride(from: 1, to: points.count, by: 3) {
                elements.append(.curve(to: points[i+2], control1: points[i], control2: points[i+1]))
            }
        }
        elements.append(.closeSubpath)
    }
}

internal nonisolated struct InsetRectangle: InsettableShape {
    let amount: CGFloat
    func path(in rect: CGRect) -> Path {
        let inset = rect.insetBy(dx: amount, dy: amount)
        return inset.isNull ? Path() : Path(inset)
    }
    func inset(by amount: CGFloat) -> some InsettableShape {
        InsetRectangle(amount: self.amount + amount)
    }
}

internal nonisolated struct InsetRoundedRectangle: InsettableShape {
    let shape: RoundedRectangle
    let amount: CGFloat
    func path(in rect: CGRect) -> Path {
        let inset = rect.insetBy(dx: amount, dy: amount)
        guard !inset.isNull else { return Path() }
        if shape.cornerSize.width <= amount && shape.cornerSize.height <= amount { return Path(inset) }
        return Path {
            $0.addRoundedRect(in: inset, cornerSize: CGSize(width: max(0, shape.cornerSize.width - amount),
                                                            height: max(0, shape.cornerSize.height - amount)),
                              style: shape.style)
        }
    }
    func inset(by amount: CGFloat) -> some InsettableShape {
        InsetRoundedRectangle(shape: shape, amount: self.amount + amount)
    }
}
