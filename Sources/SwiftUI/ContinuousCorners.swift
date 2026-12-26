// SPDX-License-Identifier: Apache-2.0

// What is drawn of a continuous rounded rectangle, which is not the outline `path(in:)` gives:
// docs/spec/SwiftUI/ShapeKinds.md, "The drawn edge of continuous corners".
import Foundation

/// The rectangle, the radii, each at most half the smaller side, and the style of a rounded rectangle.
@usableFromInline internal nonisolated struct RoundedCorners: Equatable, Sendable {
    let rect: CGRect
    let radii: CGSize
    let style: RoundedCornerStyle
}

/// Half a corner, from its side to the diagonal, as two cubics: distances from the side and along it,
/// from the corner, in radii. Fitted to `pixels_corner_*`: where the side leaves the corner room,
/// and where the corner is a quarter circle.
private nonisolated let roomyHalf: [(CGFloat, CGFloat)] = [
    (0, 2.61088), (0, 1.0328), (0, 0.91387), (0.06513, 0.67191),
    (0.10444, 0.53154), (0.18594, 0.39949), (0.29289, 0.29289),
]
private nonisolated let circularHalf: [(CGFloat, CGFloat)] = [
    (0, 1), (0, 0.92773), (0.00783, 0.85567), (0.02337, 0.78509),
    (0.06439, 0.59866), (0.15792, 0.42787), (0.29289, 0.29289),
]

/// The two cubics of half a corner of this radius along a side of this half length, cut off at the
/// middle of the side. The radius is at most the half length.
private nonisolated func cornerHalf(radius: CGFloat, across: CGFloat, halfSide: CGFloat) -> [[CGPoint]] {
    // How far the corner has turned into a circle: none while its extent of 1.528665 radii
    // (continuous_small) fits the half side, all when the radius is the half side.
    let extent: CGFloat = 1.52866495
    let circle = min(max(0, extent * radius - halfSide) / ((extent - 1) * radius), 1)
    let points = zip(roomyHalf, circularHalf).map { roomy, round in
        CGPoint(x: (roomy.0 + (round.0 - roomy.0) * circle) * across,
                y: (roomy.1 + (round.1 - roomy.1) * circle) * radius)
    }
    return [Array(points[0...3]), Array(points[3...6])].compactMap { cubic in
        // The distance along the side falls from the side toward the diagonal.
        guard cubic[0].y > halfSide else { return cubic }
        guard cubic[3].y < halfSide else { return nil }
        var low: CGFloat = 0, high: CGFloat = 1
        for _ in 0..<40 {
            let t = (low + high) / 2
            if split(cubic, at: t)[0].y > halfSide { low = t } else { high = t }
        }
        return split(cubic, at: high)
    }
}

/// The part of a cubic from `t` to its end.
private nonisolated func split(_ cubic: [CGPoint], at t: CGFloat) -> [CGPoint] {
    func between(_ a: CGPoint, _ b: CGPoint) -> CGPoint { CGPoint(x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t) }
    let first = between(cubic[0], cubic[1]), second = between(cubic[1], cubic[2]), third = between(cubic[2], cubic[3])
    let left = between(first, second), right = between(second, third)
    return [between(left, right), right, third, cubic[3]]
}

extension Path {
    /// Whether what is drawn of the path is not its elements but the corners of `drawnOutline`.
    var hasContinuousCorners: Bool { representation == .rounded && roundedCorners?.style == .continuous }

    /// The outline that is filled, stroked and clipped to. Each half of a corner turns into a circle by
    /// the room its own side leaves.
    var drawnOutline: Path {
        guard hasContinuousCorners, let corners = roundedCorners else { return self }
        let rect = corners.rect
        // A half along a vertical side, then one along a horizontal side, as distances from the corner.
        let vertical = cornerHalf(radius: corners.radii.height, across: corners.radii.width, halfSide: rect.height / 2)
        let horizontal = cornerHalf(radius: corners.radii.width, across: corners.radii.height, halfSide: rect.width / 2)
            .map { $0.map { CGPoint(x: $0.y, y: $0.x) } }
        var result = Path()
        // Clockwise from the bottom right.
        let points = [CGPoint(x: rect.maxX, y: rect.maxY), CGPoint(x: rect.minX, y: rect.maxY),
                      CGPoint(x: rect.minX, y: rect.minY), CGPoint(x: rect.maxX, y: rect.minY)]
        for (index, corner) in points.enumerated() {
            func placed(_ p: CGPoint) -> CGPoint {
                CGPoint(x: corner.x + (index == 0 || index == 3 ? -p.x : p.x), y: corner.y + (index < 2 ? -p.y : p.y))
            }
            let incoming = index % 2 == 0 ? vertical : horizontal
            let outgoing = (index % 2 == 0 ? horizontal : vertical).reversed().map { Array($0.reversed()) }
            let start = placed(incoming[0][0])
            // The outline starts at the middle of the right side, as `path(in:)` does, for its dashes.
            if index == 0 { result.elements.append(.move(to: CGPoint(x: start.x, y: rect.midY))) }
            result.elements.append(.line(to: start))
            for cubic in incoming + outgoing {
                result.elements.append(.curve(to: placed(cubic[3]), control1: placed(cubic[1]), control2: placed(cubic[2])))
            }
        }
        result.elements.append(.closeSubpath)
        result.representation = .elements
        return result
    }
}
