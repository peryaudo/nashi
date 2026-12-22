// SPDX-License-Identifier: Apache-2.0
// BezierKit's Boolean operations, which take no fill rule. It has no operation that clips an open
// line; its symmetric difference is composed here from two subtractions and a union.
import BezierKit
import CoreGraphics
import Foundation

private func path(_ elements: [Element]) -> Path {
    var components: [PathComponent] = []
    var curves: [BezierCurve] = []
    var current = CGPoint.zero, start = CGPoint.zero
    func finish() {
        if !curves.isEmpty {
            if current != start { curves.append(LineSegment(p0: current, p1: start)) }
            components.append(PathComponent(curves: curves))
        }
        curves = []
        current = start
    }
    for e in elements {
        switch e.verb {
        case 0:
            finish()
            current = e.points[0]
            start = current
        case 1: curves.append(LineSegment(p0: current, p1: e.points[0]))
        case 2: curves.append(QuadraticCurve(p0: current, p1: e.points[0], p2: e.points[1]))
        case 3: curves.append(CubicCurve(p0: current, p1: e.points[0], p2: e.points[1], p3: e.points[2]))
        default: finish()
        }
        if e.verb != 4, e.verb != 0 { current = e.points.last! }
    }
    finish()
    return Path(components: components)
}

func backend(_ op: Op, _ a: [Element], _ b: [Element], _ evenOdd: Bool) -> [Element] {
    if op.rawValue > 4 { exit(3) }
    for point in (a + b).flatMap(\.points) where !point.x.isFinite || !point.y.isFinite { exit(4) }
    let first = path(a), second = path(b)
    let result: Path
    switch op {
    case .union: result = first.union(second)
    case .intersection: result = first.intersect(second)
    case .subtracting: result = first.subtract(second)
    case .symmetricDifference: result = first.subtract(second).union(second.subtract(first))
    default: result = first.crossingsRemoved()
    }
    var output: [Element] = []
    for component in result.components {
        output.append(Element(verb: 0, points: [component.startingPoint]))
        for index in 0..<component.numberOfElements {
            let points = component.element(at: index).points
            if index == component.numberOfElements - 1 && points.count == 2 && points[1] == component.startingPoint { break }
            output.append(Element(verb: points.count - 1, points: Array(points.dropFirst())))
        }
        output.append(Element(verb: 4, points: []))
    }
    return output
}
