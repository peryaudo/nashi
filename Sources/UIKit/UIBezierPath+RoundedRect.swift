// SPDX-License-Identifier: Apache-2.0

// The rounded rectangle of UIBezierPath, fitted to the goldens of docs/spec/UIKit/UIBezierPath.md
// ("Rounded rectangles"). The multipliers are the recorded distances divided by the radius.
import CoreGraphics

// A corner and the unit directions from it along the side that arrives and the side that leaves.
private struct Corner {
    let point: CGPoint
    let incoming: CGVector
    let outgoing: CGVector

    // The point `a` along the arriving side and `b` along the leaving side.
    func at(_ a: CGFloat, _ b: CGFloat) -> CGPoint {
        CGPoint(x: point.x + a * incoming.dx + b * outgoing.dx, y: point.y + a * incoming.dy + b * outgoing.dy)
    }
}

// How far along a side a smooth corner of radius 1 reaches.
private let reach: CGFloat = 1.528665

extension CGMutablePath {
    // Sizes keep their signs: a negative width or height mirrors the construction (memo Q6).
    func addContinuousRoundedRect(_ rect: CGRect, corners: UIRectCorner, radius: CGFloat) {
        let x = rect.origin.x, y = rect.origin.y, width = rect.size.width, height = rect.size.height
        // In drawing order: top right, bottom right, bottom left, top left.
        let order: [UIRectCorner] = [.topRight, .bottomRight, .bottomLeft, .topLeft]
        var round = order.map { radius != 0 && corners.contains($0) }
        let spans = (round[0] && round[2]) || (round[1] && round[3])
        if spans && reach * radius > width && reach * radius > height { round = [true, true, true, true] }

        // Side i arrives at corner i: top, right, bottom, left.
        let lengths = [width, height, width, height]
        let collapsed = (0..<4).map { side -> Bool in
            let count = [round[side], round[(side + 3) % 4]].filter { $0 }.count
            return count > 0 && reach * radius > lengths[side] / CGFloat(count)
        }
        let shapes = [
            Corner(point: CGPoint(x: x + width, y: y), incoming: CGVector(dx: -1, dy: 0), outgoing: CGVector(dx: 0, dy: 1)),
            Corner(point: CGPoint(x: x + width, y: y + height), incoming: CGVector(dx: 0, dy: -1), outgoing: CGVector(dx: -1, dy: 0)),
            Corner(point: CGPoint(x: x, y: y + height), incoming: CGVector(dx: 1, dy: 0), outgoing: CGVector(dx: 0, dy: -1)),
            Corner(point: CGPoint(x: x, y: y), incoming: CGVector(dx: 0, dy: 1), outgoing: CGVector(dx: 1, dy: 0))
        ]
        let start = CGPoint(x: x + (collapsed[0] ? width / 2 : round[3] ? reach * radius : 0), y: y)
        move(to: start)
        let limit = min(width, height) / 2
        let allRound = !round.contains(false)
        for i in 0..<4 {
            addCorner(shapes[i], radius: round[i] ? radius : nil, limit: limit, allRound: allRound,
                      arriving: collapsed[i] ? lengths[i] / 2 : nil,
                      leaving: collapsed[(i + 1) % 4] ? lengths[(i + 1) % 4] / 2 : nil)
        }
        addLine(to: start)
    }

    // `arriving` and `leaving` are half of that side when it is too short for its smooth corners.
    // `limit` is the radius of the arc when both are.
    private func addCorner(_ c: Corner, radius: CGFloat?, limit: CGFloat, allRound: Bool,
                           arriving: CGFloat?, leaving: CGFloat?) {
        func curve(_ a: CGPoint, _ b: CGPoint, _ end: CGPoint) { addCurve(to: end, control1: a, control2: b) }
        func dot(_ p: CGPoint) { curve(p, p, p) }
        guard let r = radius else {
            addLine(to: c.at(arriving ?? 0, 0))
            if arriving != nil || leaving != nil {
                dot(c.point)
                addLine(to: c.point)
                dot(c.point)
                dot(c.point)
            }
            return
        }
        switch (arriving, leaving) {
        case (nil, nil):
            addLine(to: c.at(reach * r, 0))
            curve(c.at(1.08849296 * r, 0), c.at(0.86840694 * r, 0), c.at(0.63149379 * r, 0.07491139 * r))
            addLine(to: c.at(0.63149379 * r, 0.07491139 * r))
            curve(c.at(0.37282383 * r, 0.16905956 * r), c.at(0.16905956 * r, 0.37282383 * r),
                  c.at(0.07491139 * r, 0.63149379 * r))
            curve(c.at(0, 0.86840694 * r), c.at(0, 1.08849296 * r), c.at(0, reach * r))
        case (nil, let R?):
            addLine(to: c.at(reach * r, 0))
            curve(c.at(1.0697428 * R, 0), c.at(0.8496568 * R, 0), c.at(0.6127436 * R, 0.0749114 * R))
            addLine(to: c.at(0.6127436 * R, 0.0749114 * R))
            curve(c.at(0.2448578 * R, 0.2088109 * R), c.at(0, 0.5585041 * R), c.at(0, 0.95 * R))
            dot(c.at(0, R))
        case (let R?, nil):
            let half = R
            addLine(to: c.at(half, 0))
            dot(c.at(R, 0))
            addLine(to: c.at(0.95 * R, 0))
            curve(c.at(0.5585041 * R, 0), c.at(0.2088109 * R, 0.2448578 * R), c.at(0.0749114 * R, 0.6127436 * R))
            curve(c.at(0, 0.8496568 * R), c.at(0, 1.0697428 * R), c.at(0, 1.50991483 * R))
        case (let half?, _?):
            let R = limit
            // A rectangle with some corners left square records a slightly smaller arc.
            let arc = allRound ? R : 0.93124985 * R
            let handle = arc * (1 - 0.5522847498)
            addLine(to: c.at(half, 0))
            dot(c.at(R, 0))
            addLine(to: c.at(arc, 0))
            curve(c.at(handle, 0), c.at(0, handle), c.at(0, arc))
            dot(c.at(0, R))
        }
    }
}
