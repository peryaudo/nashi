// SPDX-License-Identifier: Apache-2.0

import CoreGraphics
import Glibc

var checks = 0
func check(_ condition: Bool, _ name: String) {
    checks += 1
    if !condition { print("failed: \(name)") }
}
func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x, y: y) }
func near(_ a: CGFloat, _ b: CGFloat) -> Bool { abs(a - b) < 1e-10 }
func nearPoint(_ a: CGPoint, _ b: CGPoint) -> Bool { near(a.x, b.x) && near(a.y, b.y) }
func nearRect(_ a: CGRect, _ b: CGRect) -> Bool {
    nearPoint(a.origin, b.origin) && near(a.width, b.width) && near(a.height, b.height)
}

if CommandLine.arguments.count > 1 {
    switch CommandLine.arguments[1] {
    case "nan-tolerance": _ = PathCore().flattened(tolerance: .nan)
    case "infinite-tolerance": _ = PathCore().flattened(tolerance: .infinity)
    case "zero-tolerance": _ = PathCore().flattened(tolerance: 0)
    case "negative-tolerance": _ = PathCore().flattened(tolerance: -1)
    case "nonfinite-point": _ = PathCore(elements: [.move(p(.infinity, 0))]).curveBounds
    case "nonfinite-radius": _ = PathCore.roundedRectangle(.zero, radiusX: .nan, radiusY: 1)
    case "invalid-sweep":
        var path = PathCore()
        path.addArc(center: .zero, radiusX: 1, radiusY: 1, start: 0, sweep: 3 * .pi)
    default: break
    }
    exit(0)
}

let rect = CGRect(x: 1, y: 2, width: 8, height: 4)
let rectangle = PathCore.rectangle(rect)
check(rectangle.elements == [.move(p(1, 2)), .line(p(9, 2)), .line(p(9, 6)), .line(p(1, 6)), .close], "rectangle elements")
check(rectangle.controlBounds == rect && rectangle.curveBounds == rect, "rectangle bounds")
let flatRect = rectangle.flattened(tolerance: 0.1)
check(flatRect.count == 1 && flatRect[0].closed && flatRect[0].points == [p(1, 2), p(9, 2), p(9, 6), p(1, 6)], "rectangle flatten and close")
check(rectangle.contains(p(5, 4), rule: .winding) && !rectangle.contains(p(10, 4), rule: .winding), "rectangle winding")
check(rectangle.contains(p(5, 4), rule: .evenOdd) && !rectangle.contains(p(0, 4), rule: .evenOdd), "rectangle parity")
check(!rectangle.contains(p(.nan, 4), rule: .winding) && !rectangle.contains(p(5, .infinity), rule: .evenOdd), "nonfinite query")
let transformed = rectangle.applying(CGAffineTransform(a: 0, b: 2, c: -1, d: 0, tx: 3, ty: -1))
check(transformed.curveBounds == CGRect(x: -3, y: 1, width: 4, height: 16), "transformed rectangle bounds")
check(transformed.elements == [.move(p(1, 1)), .line(p(1, 17)), .line(p(-3, 17)), .line(p(-3, 1)), .close], "transformed rectangle elements")

let quad = PathCore(elements: [.move(p(0, 0)), .quad(control: p(2, 4), end: p(4, 0))])
check(quad.controlBounds == CGRect(x: 0, y: 0, width: 4, height: 4), "quadratic control bounds")
check(nearRect(quad.curveBounds, CGRect(x: 0, y: 0, width: 4, height: 2)), "quadratic curve bounds")
check(quad.contains(p(2, 1), rule: .winding) && !quad.contains(p(2, 3), rule: .winding), "quadratic implicit closing edge")
let coarse = quad.flattened(tolerance: 4)
let fine = quad.flattened(tolerance: 0.5)
check(coarse.count == 1 && coarse[0].points == [p(0, 0), p(4, 0)] && !coarse[0].closed, "coarse quadratic")
check(fine.count == 1 && fine[0].points == [p(0, 0), p(1, 1.5), p(2, 2), p(3, 1.5), p(4, 0)], "fine quadratic")
check(quad.applying(CGAffineTransform(translationX: 3, y: -2)).elements == [.move(p(3, -2)), .quad(control: p(5, 2), end: p(7, -2))], "transform quadratic control")

let cubic = PathCore(elements: [.move(p(0, 0)), .cubic(control1: p(0, 4), control2: p(4, 4), end: p(4, 0))])
check(cubic.controlBounds == CGRect(x: 0, y: 0, width: 4, height: 4), "cubic control bounds")
check(nearRect(cubic.curveBounds, CGRect(x: 0, y: 0, width: 4, height: 3)), "cubic curve bounds")
check(cubic.contains(p(2, 2), rule: .evenOdd) && !cubic.contains(p(2, 3.5), rule: .evenOdd), "cubic containment")
let cubicFlat = cubic.flattened(tolerance: 1.25)
check(cubicFlat.count == 1 && cubicFlat[0].points == [p(0, 0), p(2, 3), p(4, 0)], "cubic midpoint subdivision")
check(cubic.applying(CGAffineTransform(scaleX: 2, y: -1)).elements == [.move(p(0, 0)), .cubic(control1: p(0, -4), control2: p(8, -4), end: p(8, 0))], "transform cubic controls")
let reversing = PathCore(elements: [.move(p(0, 0)), .quad(control: p(4, 0), end: p(0, 0))])
check(reversing.flattened(tolerance: 0.1)[0].points == [p(0, 0), p(2, 0), p(0, 0)], "collinear curve reversing at midpoint")
let twoExtrema = PathCore(elements: [.move(p(0, 0)), .cubic(control1: p(6, 0), control2: p(-6, 0), end: p(0, 0))])
let extent = CGFloat(sqrt(3.0))
check(nearRect(twoExtrema.curveBounds, CGRect(x: -extent, y: 0, width: 2 * extent, height: 0)), "cubic two interior extrema")

let ellipse = PathCore.ellipse(rect)
check(ellipse.elements.count == 6 && nearRect(ellipse.curveBounds, rect), "ellipse four quadrants and bounds")
if case .cubic(_, _, let end) = ellipse.elements[4] { check(end == p(9, 4), "ellipse returns exactly to start") }
else { check(false, "ellipse returns exactly to start") }
check(ellipse.contains(p(5, 4), rule: .winding) && !ellipse.contains(p(1.1, 2.1), rule: .winding), "ellipse containment")
let round = PathCore.roundedRectangle(rect, radiusX: 2, radiusY: 1)
check(nearRect(round.curveBounds, rect) && round.elements.count == 9, "rounded rectangle bounds and elements")
check(round.contains(p(5, 4), rule: .evenOdd) && !round.contains(p(1.1, 2.1), rule: .evenOdd), "rounded rectangle containment")
check(PathCore.roundedRectangle(rect, radiusX: 0, radiusY: 1).elements == rectangle.elements, "zero corner radius")
check(PathCore.roundedRectangle(rect, radiusX: 20, radiusY: 20).elements == PathCore.roundedRectangle(rect, radiusX: 4, radiusY: 2).elements, "clamped corner radius")
var arc = PathCore()
arc.addArc(center: p(0, 0), radiusX: 2, radiusY: 2, start: 0, sweep: -.pi / 2)
check(arc.elements.count == 2 && nearRect(arc.curveBounds, CGRect(x: 0, y: -2, width: 2, height: 2)), "negative quarter arc")
let k = CGFloat(4.0 / 3.0 * (sqrt(2.0) - 1)) * 2
if case .cubic(let a, let b, let end) = arc.elements.last {
    check(nearPoint(a, p(2, -k)) && nearPoint(b, p(k, -2)) && nearPoint(end, p(0, -2)), "quarter arc tangent controls")
} else { check(false, "quarter arc tangent controls") }
arc.addArc(center: p(0, 0), radiusX: 2, radiusY: 2, start: .pi, sweep: 0)
if case .line(let end) = arc.elements.last { check(nearPoint(end, p(-2, 0)), "arc connects with line") }
else { check(false, "arc connects with line") }

let inner = PathCore.rectangle(CGRect(x: 3, y: 3, width: 4, height: 2))
let nested = PathCore(elements: rectangle.elements + inner.elements)
check(nested.contains(p(5, 4), rule: .winding) && !nested.contains(p(5, 4), rule: .evenOdd), "same-direction nested contours")
let reversed = PathCore(elements: [.move(p(3, 3)), .line(p(3, 5)), .line(p(7, 5)), .line(p(7, 3)), .close])
let hole = PathCore(elements: rectangle.elements + reversed.elements)
check(!hole.contains(p(5, 4), rule: .winding) && !hole.contains(p(5, 4), rule: .evenOdd), "opposite-direction hole")
check(hole.contains(p(2, 4), rule: .winding) && hole.contains(p(2, 4), rule: .evenOdd), "ring interior")
let continued = PathCore(elements: [.move(p(1, 2)), .line(p(3, 4)), .close, .line(p(5, 6))]).flattened(tolerance: 1)
check(continued.count == 2 && continued[0].closed && !continued[1].closed && continued[1].points == [p(1, 2), p(5, 6)], "close restores subpath start")
let moved = PathCore(elements: [.move(p(7, -3))])
check(moved.controlBounds == CGRect(x: 7, y: -3, width: 0, height: 0) && moved.curveBounds == moved.controlBounds, "move-only bounds")
check(!moved.contains(p(7, -3), rule: .winding), "move-only containment")
check(PathCore().controlBounds.isNull && PathCore().curveBounds.isNull && PathCore().flattened(tolerance: 1).isEmpty, "empty path")
print("checks: \(checks)")
