// SPDX-License-Identifier: Apache-2.0

// The transform matrix of Core Animation (docs/spec/QuartzCore/CATransform3D.md).
// https://developer.apple.com/documentation/quartzcore/catransform3d
@_exported import CoreGraphics
import Glibc

@frozen
public struct CATransform3D: Sendable, BitwiseCopyable {
    public var m11: CGFloat
    public var m12: CGFloat
    public var m13: CGFloat
    public var m14: CGFloat
    public var m21: CGFloat
    public var m22: CGFloat
    public var m23: CGFloat
    public var m24: CGFloat
    public var m31: CGFloat
    public var m32: CGFloat
    public var m33: CGFloat
    public var m34: CGFloat
    public var m41: CGFloat
    public var m42: CGFloat
    public var m43: CGFloat
    public var m44: CGFloat

    public init() {
        self.init(entries: Array(repeating: 0, count: 16))
    }

    public init(
        m11: CGFloat, m12: CGFloat, m13: CGFloat, m14: CGFloat,
        m21: CGFloat, m22: CGFloat, m23: CGFloat, m24: CGFloat,
        m31: CGFloat, m32: CGFloat, m33: CGFloat, m34: CGFloat,
        m41: CGFloat, m42: CGFloat, m43: CGFloat, m44: CGFloat
    ) {
        self.m11 = m11
        self.m12 = m12
        self.m13 = m13
        self.m14 = m14
        self.m21 = m21
        self.m22 = m22
        self.m23 = m23
        self.m24 = m24
        self.m31 = m31
        self.m32 = m32
        self.m33 = m33
        self.m34 = m34
        self.m41 = m41
        self.m42 = m42
        self.m43 = m43
        self.m44 = m44
    }

    fileprivate init(entries: [CGFloat]) {
        self.init(
            m11: entries[0], m12: entries[1], m13: entries[2], m14: entries[3],
            m21: entries[4], m22: entries[5], m23: entries[6], m24: entries[7],
            m31: entries[8], m32: entries[9], m33: entries[10], m34: entries[11],
            m41: entries[12], m42: entries[13], m43: entries[14], m44: entries[15])
    }

    fileprivate var entries: [CGFloat] {
        [m11, m12, m13, m14, m21, m22, m23, m24, m31, m32, m33, m34, m41, m42, m43, m44]
    }
}

public let CATransform3DIdentity: CATransform3D = CATransform3DMakeScale(1, 1, 1)

public func CATransform3DMakeTranslation(_ tx: CGFloat, _ ty: CGFloat, _ tz: CGFloat) -> CATransform3D {
    var result = CATransform3DIdentity
    result.m41 = tx
    result.m42 = ty
    result.m43 = tz
    return result
}

public func CATransform3DMakeScale(_ sx: CGFloat, _ sy: CGFloat, _ sz: CGFloat) -> CATransform3D {
    var result = CATransform3D()
    result.m11 = sx
    result.m22 = sy
    result.m33 = sz
    result.m44 = 1
    return result
}

public func CATransform3DMakeRotation(_ angle: CGFloat, _ x: CGFloat, _ y: CGFloat, _ z: CGFloat) -> CATransform3D {
    let squaredLength = x * x + y * y + z * z
    let length = squaredLength.squareRoot()
    if length < 1e-6 { return CATransform3DIdentity }
    let reciprocal = 1 / length
    let x = x * reciprocal, y = y * reciprocal, z = z * reciprocal
    var c = CGFloat(cos(Double(angle))), s = CGFloat(sin(Double(angle)))
    let angularTolerance = CGFloat(1e-7)
    if abs(s) < angularTolerance {
        s = 0
        c = c.sign == .minus ? -1 : 1
    }
    if abs(c) < angularTolerance {
        c = 0
        s = s.sign == .minus ? -1 : 1
    }
    let k = 1 - c
    // Preserve the unaffected axis for rotations about a coordinate axis.
    if abs(x) == 1 && y == 0 && z == 0 {
        return CATransform3D(entries: [1, 0, 0, 0, 0, c, x * s, 0, 0, -x * s, c, 0, 0, 0, 0, 1])
    }
    if abs(y) == 1 && x == 0 && z == 0 {
        return CATransform3D(entries: [c, 0, -y * s, 0, 0, 1, 0, 0, y * s, 0, c, 0, 0, 0, 0, 1])
    }
    if abs(z) == 1 && x == 0 && y == 0 {
        return CATransform3D(entries: [c, z * s, 0, 0, -z * s, c, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1])
    }
    return CATransform3D(entries: [
        (x * x).addingProduct(c, 1 - x * x), (z * s).addingProduct(x * k, y), (-y * s).addingProduct(x * k, z), 0,
        (-z * s).addingProduct(x * k, y), (y * y).addingProduct(c, 1 - y * y), (x * s).addingProduct(y * k, z), 0,
        (y * s).addingProduct(x * k, z), (-x * s).addingProduct(y * k, z), (z * z).addingProduct(c, 1 - z * z), 0,
        0, 0, 0, 1])
}

public func CATransform3DTranslate(_ t: CATransform3D, _ tx: CGFloat, _ ty: CGFloat, _ tz: CGFloat) -> CATransform3D {
    let a = t.entries
    var result = a
    for j in 0..<4 {
        result[12 + j] = a[12 + j].addingProduct(tx, a[j]).addingProduct(ty, a[4 + j]).addingProduct(tz, a[8 + j])
    }
    return CATransform3D(entries: result)
}

public func CATransform3DScale(_ t: CATransform3D, _ sx: CGFloat, _ sy: CGFloat, _ sz: CGFloat) -> CATransform3D {
    let a = t.entries
    let factors = [sx, sy, sz]
    var result = a
    for i in 0..<3 {
        for j in 0..<4 { result[i * 4 + j] = factors[i] * a[i * 4 + j] }
    }
    return CATransform3D(entries: result)
}

public func CATransform3DRotate(_ t: CATransform3D, _ angle: CGFloat, _ x: CGFloat, _ y: CGFloat, _ z: CGFloat) -> CATransform3D {
    let rotation = CATransform3DMakeRotation(angle, x, y, z)
    return CATransform3DConcat(rotation, t)
}

public func CATransform3DConcat(_ a: CATransform3D, _ b: CATransform3D) -> CATransform3D {
    let lhs = a.entries, rhs = b.entries
    var result = Array(repeating: CGFloat.zero, count: 16)
    for i in 0..<4 {
        for j in 0..<4 {
            result[i * 4 + j] = (lhs[i * 4] * rhs[j])
                .addingProduct(lhs[i * 4 + 1], rhs[4 + j])
                .addingProduct(lhs[i * 4 + 2], rhs[8 + j])
                .addingProduct(lhs[i * 4 + 3], rhs[12 + j])
        }
    }
    return CATransform3D(entries: result)
}

public func CATransform3DInvert(_ t: CATransform3D) -> CATransform3D {
    if CATransform3DIsAffine(t) {
        return CATransform3DMakeAffineTransform(CATransform3DGetAffineTransform(t).inverted())
    }
    return inverseSpatialTransform(t) ?? t
}

internal func inverseSpatialTransform(_ t: CATransform3D) -> CATransform3D? {
    let a = t.entries
    func minor(_ row: Int, _ column: Int) -> CGFloat {
        let rows = (0..<4).reversed().filter { $0 != row }
        let columns = (0..<4).filter { $0 != column }
        let m = columns.flatMap { j in rows.map { i in a[i * 4 + j] } }
        // The cofactor expansion has a fixed product and accumulation order.
        let u = (-m[4] * m[8]).addingProduct(m[5], m[7])
        let v = column == 3 && (row == 1 || row == 2)
            ? (-m[5] * m[6]).addingProduct(m[3], m[8])
            : (m[3] * m[8]).addingProduct(-m[5], m[6])
        let w = (-m[3] * m[7]).addingProduct(m[4], m[6])
        if row == 0 {
            return (m[1] * v).addingProduct(m[2], w).addingProduct(m[0], u)
        }
        let sum = (m[0] * u).addingProduct(m[2], w)
        if row == 3 && column == 0 {
            return sum + m[1] * v
        }
        return sum.addingProduct(m[1], v)
    }
    let determinant = (a[2] * minor(0, 2)).addingProduct(a[0], minor(0, 0))
        - (a[3] * minor(0, 3)).addingProduct(a[1], minor(0, 1))
    guard determinant != 0 else { return nil }
    let reciprocal = 1 / determinant
    return CATransform3D(entries: (0..<16).map { index in
        let i = index / 4, j = index % 4
        let cofactor = minor(j, i)
        return ((i + j).isMultiple(of: 2) ? cofactor : -cofactor) * reciprocal
    })
}

public func CATransform3DIsIdentity(_ t: CATransform3D) -> Bool {
    CATransform3DEqualToTransform(t, CATransform3DIdentity)
}

public func CATransform3DEqualToTransform(_ a: CATransform3D, _ b: CATransform3D) -> Bool {
    a.entries == b.entries
}

public func CATransform3DIsAffine(_ t: CATransform3D) -> Bool {
    t.m13 == 0 && t.m14 == 0 && t.m23 == 0 && t.m24 == 0 &&
        t.m31 == 0 && t.m32 == 0 && t.m33 == 1 && t.m34 == 0 && t.m43 == 0 && t.m44 == 1
}

public func CATransform3DMakeAffineTransform(_ m: CGAffineTransform) -> CATransform3D {
    CATransform3D(entries: [m.a, m.b, 0, 0, m.c, m.d, 0, 0, 0, 0, 1, 0, m.tx, m.ty, 0, 1])
}

public func CATransform3DGetAffineTransform(_ t: CATransform3D) -> CGAffineTransform {
    CGAffineTransform(a: t.m11, b: t.m12, c: t.m21, d: t.m22, tx: t.m41, ty: t.m42)
}
