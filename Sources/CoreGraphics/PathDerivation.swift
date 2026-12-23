// SPDX-License-Identifier: Apache-2.0

internal import NashiRuntime
import Glibc

// The paths CGPath derives from a path: docs/spec/CoreGraphics/PathDerived.md.
extension CGPath {
    public func copy(using transform: UnsafePointer<CGAffineTransform>?) -> CGPath? {
        let t = transform?.pointee
        if let t, [t.a, t.b, t.c, t.d, t.tx, t.ty].contains(where: \.isNaN) { return nil }
        let result = CGPath()
        self.transfer(to: result, transform: t)
        return result
    }

    public func copy(strokingWithWidth lineWidth: CGFloat, lineCap: CGLineCap, lineJoin: CGLineJoin,
                     miterLimit: CGFloat, transform: CGAffineTransform = .identity) -> CGPath {
        guard [CGLineCap.butt, .round, .square].contains(lineCap),
              [CGLineJoin.miter, .round, .bevel].contains(lineJoin) else {
            nashiUnimplemented("CGPath.copy(strokingWithWidth:lineCap:lineJoin:miterLimit:transform:)")
        }
        return Self.stroked(core.strokedPath(width: lineWidth, cap: lineCap, join: lineJoin,
                                         miterLimit: miterLimit).applying(transform))
    }

    public func copy(dashingWithPhase phase: CGFloat, lengths: [CGFloat],
                     transform: CGAffineTransform = .identity) -> CGPath {
        Self.stroked(core.dashedCurves(lengths: lengths, phase: phase).applying(transform))
    }

    private static func stroked(_ core: PathCore) -> CGPath {
        let result = CGPath()
        result.core = core
        result.isStroked = true
        return result
    }

    public func flattened(threshold: CGFloat) -> CGPath {
        let result = CGPath()
        result.core = core.flattenedElements(threshold: threshold)
        // A rectangle stays one, though not the builder's (U60).
        result.rectangleDescriptor = rectangleDescriptor
        return result
    }

    public func componentsSeparated(using rule: CGPathFillRule = .winding) -> [CGPath] {
        PathSets(self).components(of: core, rule: rule).map(Self.region)
    }

    public func normalized(using rule: CGPathFillRule = .winding) -> CGPath {
        combined(.union, with: CGPath(), rule: rule)
    }

    public func union(_ other: CGPath, using rule: CGPathFillRule = .winding) -> CGPath {
        combined(.union, with: other, rule: rule)
    }

    public func intersection(_ other: CGPath, using rule: CGPathFillRule = .winding) -> CGPath {
        combined(.intersection, with: other, rule: rule)
    }

    public func subtracting(_ other: CGPath, using rule: CGPathFillRule = .winding) -> CGPath {
        combined(.difference, with: other, rule: rule)
    }

    public func symmetricDifference(_ other: CGPath, using rule: CGPathFillRule = .winding) -> CGPath {
        combined(.symmetricDifference, with: other, rule: rule)
    }

    public func lineIntersection(_ other: CGPath, using rule: CGPathFillRule = .winding) -> CGPath {
        clipped(by: other, keepingInside: true, rule: rule)
    }

    public func lineSubtracting(_ other: CGPath, using rule: CGPathFillRule = .winding) -> CGPath {
        clipped(by: other, keepingInside: false, rule: rule)
    }

    public func intersects(_ other: CGPath, using rule: CGPathFillRule = .winding) -> Bool {
        !intersection(other, using: rule).isEmpty
    }

    private func combined(_ operation: PathSets.Operation, with other: CGPath, rule: CGPathFillRule) -> CGPath {
        Self.region(PathSets(self, other).combined(operation, core, other.core, rule: rule))
    }

    private func clipped(by other: CGPath, keepingInside: Bool, rule: CGPathFillRule) -> CGPath {
        let result = Self.derived(PathSets(self, other).clippedLines(of: core, by: other.core,
                                                                    keepingInside: keepingInside, rule: rule))
        result.isClippedLine = !result.isEmpty
        return result
    }

    // A region's answer is unequal to a built path with the same elements
    // (PathDerived U29, U34, U39).
    private static func region(_ core: PathCore) -> CGPath {
        let result = derived(core)
        result.isRegion = !result.isEmpty
        return result
    }

    private static func derived(_ core: PathCore) -> CGPath {
        let result = CGPath()
        result.core = core
        // An answer that is a rectangle counts as one (PathDerived U29).
        if let bounds = core.rectangleBounds { result.rectangleDescriptor = (bounds, true) }
        return result
    }
}

extension PathCore {
    // Each curve becomes a power of two of chords at equal parameter steps,
    // enough for the bound its second differences give (U58–U60).
    func flattenedElements(threshold: CGFloat) -> PathCore {
        let tolerance = abs(threshold)
        let limit = 1 << 17
        var result = PathCore()
        var current = CGPoint.zero, start = CGPoint.zero
        func chords(_ p: [CGPoint]) {
            let degree = p.count - 1
            var bend: CGFloat = 0
            for i in 0...(degree - 2) {
                let x = p[i].x - 2 * p[i + 1].x + p[i + 2].x
                let y = p[i].y - 2 * p[i + 1].y + p[i + 2].y
                bend = max(bend, CGFloat(hypot(Double(x), Double(y))))
            }
            let needed = CGFloat(degree * (degree - 1)) / 8 * bend
            var count = 1
            if tolerance.isFinite && needed.isFinite {
                while count < limit && CGFloat(count) * CGFloat(count) * tolerance < needed { count *= 2 }
            }
            for i in 1..<max(1, count) {
                let t = CGFloat(i) / CGFloat(count), s = 1 - t
                let weights = degree == 2 ? [s * s, 2 * s * t, t * t]
                    : [s * s * s, 3 * s * s * t, 3 * s * t * t, t * t * t]
                var point = CGPoint.zero
                for (weight, control) in zip(weights, p) {
                    point.x += weight * control.x
                    point.y += weight * control.y
                }
                result.elements.append(.line(point))
            }
            result.elements.append(.line(p[degree]))
            current = p[degree]
        }
        for element in elements {
            switch element {
            case .move(let p):
                start = p
                current = p
                result.elements.append(element)
            case .line(let p):
                current = p
                result.elements.append(element)
            case .close:
                current = start
                result.elements.append(element)
            case .quad(let c, let p): chords([current, c, p])
            case .cubic(let a, let b, let p): chords([current, a, b, p])
            }
        }
        return result
    }
}

private extension PathCore {
    // The bounds of a single closed axis-aligned rectangle of positive area.
    var rectangleBounds: CGRect? {
        guard elements.count == 5, elements[4] == .close, case .move(let a) = elements[0],
              case .line(let b) = elements[1], case .line(let c) = elements[2],
              case .line(let d) = elements[3], (b - a).cross(c - b) > 0,
              a.y == b.y && b.x == c.x && c.y == d.y && d.x == a.x
                  || a.x == b.x && b.y == c.y && c.x == d.x && d.y == a.y
        else { return nil }
        return Self.pointBounds([a, b, c, d])
    }
}
