// SPDX-License-Identifier: Apache-2.0

import Glibc
// Geometry and unpremultiplied component interpolation from Gradients.md,
// D5, D8–D12 and oracle observations U4–U5, U17–U27.
struct GradientStop {
    let location: Double
    let components: [Double]
}

struct GradientRamp {
    private let stops: [GradientStop]

    init?(stops: [GradientStop]) {
        guard let first = stops.first, !first.components.isEmpty,
              stops.allSatisfy({ (0...1).contains($0.location) &&
                  $0.components.count == first.components.count &&
                  $0.components.allSatisfy(\.isFinite) }) else { return nil }
        // Swift's stable sort preserves the order across a discontinuity.
        self.stops = stops.sorted { $0.location < $1.location }
    }

    func color(at parameter: Double, extensionOptions: GradientExtensions = []) -> [Double]? {
        guard let t = extensionOptions.location(parameter) else { return nil }
        // U5: a repeated zero stop suppresses the before-start extension and its boundary.
        if t == 0 && stops.count > 1 && stops[0].location == 0 && stops[1].location == 0 {
            return nil
        }
        if t < stops[0].location { return stops[0].components }
        // U5: at a repeated location use the incoming color.
        let upper = stops.firstIndex { $0.location >= t }
        guard let upper else { return stops.last!.components }
        guard upper > 0 else { return stops[0].components }
        let left = stops[upper - 1], right = stops[upper]
        let fraction = (t - left.location) / (right.location - left.location)
        return zip(left.components, right.components).map { (1 - fraction) * $0 + fraction * $1 }
    }
}

struct GradientExtensions: OptionSet {
    let rawValue: UInt32
    static let before = Self(rawValue: 1)
    static let after = Self(rawValue: 2)

    func location(_ parameter: Double) -> Double? {
        guard parameter.isFinite else { return nil }
        if parameter < 0 { return contains(.before) ? 0 : nil }
        if parameter > 1 { return contains(.after) ? 1 : nil }
        return parameter
    }
}

enum GradientGeometry {
    typealias Point = (x: Double, y: Double)

    static func linear(at point: Point, start: Point, end: Point) -> Double? {
        let dx = end.x - start.x, dy = end.y - start.y
        let px = point.x - start.x, py = point.y - start.y
        guard [dx, dy, px, py].allSatisfy(\.isFinite) else { return nil }
        // Power-of-two scaling preserves exact start and end projections.
        let scale = max(abs(dx), abs(dy)).binade
        // U20: coincident points split the plane vertically into extensions.
        if scale == 0 { return px < 0 ? -1 : (px > 0 ? 2 : 0) }
        let x = dx / scale, y = dy / scale
        let t = ((px / scale) * x + (py / scale) * y) / (x * x + y * y)
        return t.isFinite ? t : nil
    }

    // Return the largest allowed raw root, preserving which extension was used.
    static func radial(at point: Point, start: Point, startRadius: Double,
                       end: Point, endRadius: Double, extensionOptions: GradientExtensions = []) -> Double? {
        let dx = end.x - start.x, dy = end.y - start.y
        let px = point.x - start.x, py = point.y - start.y
        let r0 = abs(startRadius), r1 = abs(endRadius)
        guard [dx, dy, px, py, r0, r1].allSatisfy(\.isFinite) else { return nil }
        if dx == 0 && dy == 0 && r0 == r1 {
            let distance = hypot(px, py)
            if distance == r0 { return 0 }
            let t: Double = distance < r0 ? -1 : 2
            return extensionOptions.location(t) == nil ? nil : t
        }
        guard r0 != 0 || r1 != 0 else { return nil }
        // A power-of-two normalization preserves the geometry's significant
        // bits, even when the normalization changes with the point.
        let scale = max(abs(dx), abs(dy), abs(px), abs(py), r0, r1).binade
        let x = dx / scale, y = dy / scale
        let u = px / scale, v = py / scale
        let radius = r0 / scale, dr = (r1 - r0) / scale
        // |p - (start + t*d)|² = (r0 + t*dr)².
        // Keep the squared center distance in the polynomial so an
        // irrational distance does not round before it is squared.
        let a = x * x + y * y - dr * dr
        let b = -2 * (u * x + v * y + radius * dr)
        let c = u * u + v * v - radius * radius
        let roots: [Double]
        if a == 0 {
            // U26: at the common tangent point, every circle passes through
            // the point and the boundary uses the start color.
            if b == 0 { return c == 0 ? 0 : nil }
            roots = [-c / b]
        } else {
            // The zero-radius circle passes through the apex alone. Compare
            // its coordinates without dividing by the radius difference or
            // computing a discriminant that can round below zero.
            if dr != 0 && u * dr == -radius * x && v * dr == -radius * y {
                let t = -radius / dr
                return extensionOptions.location(t) == nil ? nil : t
            }
            let discriminant = b * b - 4 * a * c
            guard discriminant >= 0 else { return nil }
            let root = discriminant.squareRoot()
            // Avoid cancellation when one root is small relative to the other.
            let q = -0.5 * (b + (b < 0 ? -root : root))
            roots = q == 0 ? [-b / (2 * a)] : [q / a, c / q]
        }
        return roots.filter { radius + $0 * dr >= 0 && extensionOptions.location($0) != nil }.max()
    }
}
