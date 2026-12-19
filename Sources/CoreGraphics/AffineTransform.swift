// SPDX-License-Identifier: Apache-2.0

// The affine transform of Core Graphics (docs/spec/CoreGraphics/CGAffineTransform.md).
import Glibc

@frozen
public struct CGAffineTransform: Sendable, BitwiseCopyable {
    public var a: CGFloat
    public var b: CGFloat
    public var c: CGFloat
    public var d: CGFloat
    public var tx: CGFloat
    public var ty: CGFloat

    public init() {
        self.init(0, 0, 0, 0, 0, 0)
    }

    public init(a: CGFloat, b: CGFloat, c: CGFloat, d: CGFloat, tx: CGFloat, ty: CGFloat) {
        self.a = a
        self.b = b
        self.c = c
        self.d = d
        self.tx = tx
        self.ty = ty
    }

    public init(_ a: CGFloat, _ b: CGFloat, _ c: CGFloat, _ d: CGFloat, _ tx: CGFloat, _ ty: CGFloat) {
        self.init(a: a, b: b, c: c, d: d, tx: tx, ty: ty)
    }

    public init(rotationAngle angle: CGFloat) {
        let cosine = CGFloat(cos(Double(angle)))
        let sine = CGFloat(sin(Double(angle)))
        self.init(cosine, sine, -sine, cosine, 0, 0)
    }

    public init(scaleX sx: CGFloat, y sy: CGFloat) {
        self.init(sx, 0, 0, sy, 0, 0)
    }

    public init(translationX tx: CGFloat, y ty: CGFloat) {
        self.init(1, 0, 0, 1, tx, ty)
    }

    public init(_ components: CGAffineTransformComponents) {
        let rotation = CGAffineTransform(rotationAngle: components.rotation)
        let sx = components.scale.width
        let sy = components.scale.height
        let shear = sy * components.horizontalShear
        self.init(sx * rotation.a, sx * rotation.b,
                  (sy * rotation.c).addingProduct(shear, rotation.a),
                  (sy * rotation.d).addingProduct(shear, rotation.b),
                  components.translation.dx, components.translation.dy)
    }

    public static var identity: CGAffineTransform {
        CGAffineTransform(1, 0, 0, 1, 0, 0)
    }

    public var isIdentity: Bool {
        self == .identity
    }

    public func concatenating(_ t2: CGAffineTransform) -> CGAffineTransform {
        CGAffineTransform(
            (b * t2.c).addingProduct(a, t2.a),
            (b * t2.d).addingProduct(a, t2.b),
            (d * t2.c).addingProduct(c, t2.a),
            (d * t2.d).addingProduct(c, t2.b),
            (ty * t2.c).addingProduct(tx, t2.a) + t2.tx,
            (ty * t2.d).addingProduct(tx, t2.b) + t2.ty)
    }

    public func inverted() -> CGAffineTransform {
        let determinant = (-b * c).addingProduct(a, d)
        guard determinant != 0 else { return self }
        let reciprocal = 1 / determinant
        let ia = d * reciprocal, ib = -b * reciprocal
        let ic = -c * reciprocal, id = a * reciprocal
        return CGAffineTransform(ia, ib, ic, id,
                                 (-tx * ia).addingProduct(-ty, ic),
                                 (-ty * id).addingProduct(-tx, ib))
    }

    public func rotated(by angle: CGFloat) -> CGAffineTransform {
        var result = CGAffineTransform(rotationAngle: angle).concatenating(self)
        result.tx = tx
        result.ty = ty
        return result
    }

    public func scaledBy(x sx: CGFloat, y sy: CGFloat) -> CGAffineTransform {
        CGAffineTransform(sx * a, sx * b, sy * c, sy * d, tx, ty)
    }

    public func translatedBy(x tx: CGFloat, y ty: CGFloat) -> CGAffineTransform {
        CGAffineTransform(a, b, c, d,
                          self.tx.addingProduct(tx, a).addingProduct(ty, c),
                          self.ty.addingProduct(tx, b).addingProduct(ty, d))
    }

    public func decomposed() -> CGAffineTransformComponents {
        let angle = CGFloat(atan2(Double(b), Double(a)))
        let cosine = CGFloat(cos(Double(angle)))
        let sine = CGFloat(sin(Double(angle)))
        let sx = abs(b) > abs(a) ? b / sine : a / cosine
        let sy = (-c * sine).addingProduct(d, cosine)
        let mirrored = sy < 0
        let shear = sy == 0 || sy.isNaN ? 0 : (d * sine).addingProduct(c, cosine) / sy
        return CGAffineTransformComponents(scale: CGSize(width: mirrored ? -sx : sx, height: mirrored ? -sy : sy),
                                           horizontalShear: shear,
                                           rotation: mirrored ? angle - CGFloat(copysign(Double.pi, Double(angle))) : angle,
                                           translation: CGVector(dx: tx, dy: ty))
    }
}

extension CGAffineTransform: Equatable {
    public static func == (lhs: CGAffineTransform, rhs: CGAffineTransform) -> Bool {
        lhs.a == rhs.a && lhs.b == rhs.b && lhs.c == rhs.c && lhs.d == rhs.d && lhs.tx == rhs.tx && lhs.ty == rhs.ty
    }
}

extension CGAffineTransform: Hashable {
    public func hash(into hasher: inout Hasher) {
        hasher.combine(a)
        hasher.combine(b)
        hasher.combine(c)
        hasher.combine(d)
        hasher.combine(tx)
        hasher.combine(ty)
    }
}

extension CGAffineTransform: Codable {
    public init(from decoder: any Decoder) throws {
        var container = try decoder.unkeyedContainer()
        a = try container.decode(CGFloat.self)
        b = try container.decode(CGFloat.self)
        c = try container.decode(CGFloat.self)
        d = try container.decode(CGFloat.self)
        tx = try container.decode(CGFloat.self)
        ty = try container.decode(CGFloat.self)
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.unkeyedContainer()
        try container.encode(a)
        try container.encode(b)
        try container.encode(c)
        try container.encode(d)
        try container.encode(tx)
        try container.encode(ty)
    }
}

@frozen
public struct CGAffineTransformComponents: Sendable, BitwiseCopyable {
    public var scale: CGSize
    public var horizontalShear: CGFloat
    public var rotation: CGFloat
    public var translation: CGVector

    public init() {
        self.init(scale: .zero, horizontalShear: 0, rotation: 0, translation: .zero)
    }

    public init(
        scale: CGSize = .init(width: 1, height: 1),
        horizontalShear: CGFloat = 0,
        rotation: CGFloat = 0,
        translation: CGVector = .zero
    ) {
        self.scale = scale
        self.horizontalShear = horizontalShear
        self.rotation = rotation
        self.translation = translation
    }
}

extension CGPoint {
    public func applying(_ t: CGAffineTransform) -> CGPoint {
        CGPoint(x: (y * t.c).addingProduct(x, t.a) + t.tx,
                y: (y * t.d).addingProduct(x, t.b) + t.ty)
    }
}

extension CGSize {
    public func applying(_ t: CGAffineTransform) -> CGSize {
        CGSize(width: (height * t.c).addingProduct(width, t.a),
               height: (height * t.d).addingProduct(width, t.b))
    }
}

extension CGRect {
    public func applying(_ t: CGAffineTransform) -> CGRect {
        if isNull || isInfinite { return self }
        let corners = [
            CGPoint(x: minX, y: minY).applying(t),
            CGPoint(x: maxX, y: minY).applying(t),
            CGPoint(x: minX, y: maxY).applying(t),
            CGPoint(x: maxX, y: maxY).applying(t)
        ]
        let xBounds = Self.transformedBounds(corners.map { $0.x })
        let yBounds = Self.transformedBounds(corners.map { $0.y })
        return CGRect(x: xBounds.lower, y: yBounds.lower,
                      width: xBounds.upper - xBounds.lower,
                      height: yBounds.upper - yBounds.lower)
    }

    private static func transformedBounds(_ coordinates: [CGFloat]) -> (lower: CGFloat, upper: CGFloat) {
        let start = coordinates[0]
        let adjacent1 = coordinates[1]
        let adjacent2 = coordinates[2]
        let opposite = coordinates[3]
        var lower = start
        var upper = start
        if !adjacent1.isNaN && !adjacent2.isNaN {
            lower = min(lower, min(adjacent1, adjacent2))
            upper = max(upper, max(adjacent1, adjacent2))
        }
        if opposite < lower { lower = opposite }
        if opposite > upper { upper = opposite }
        return (lower, upper)
    }
}
