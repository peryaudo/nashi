// SPDX-License-Identifier: Apache-2.0
import QuartzCore
import ProbeKit

private func values(_ t: CATransform3D) -> [Double] {
    [t.m11, t.m12, t.m13, t.m14, t.m21, t.m22, t.m23, t.m24, t.m31, t.m32, t.m33, t.m34, t.m41, t.m42, t.m43, t.m44].map { Double($0) }
}

private func bits(_ t: CATransform3D) -> [String] {
    values(t).map { $0.isNaN ? "nan" : String($0.bitPattern, radix: 16) }
}

func probe_QuartzCore_CATransform3D_concat_nonfinite_affine(_ r: Recorder) {
    let a = CATransform3DMakeAffineTransform(CGAffineTransform(a: 2, b: 3, c: 5, d: 7, tx: 11, ty: 13))
    let b = CATransform3DMakeAffineTransform(CGAffineTransform(a: -4, b: 6, c: 8, d: -9, tx: 17, ty: -19))
    let fields: [WritableKeyPath<CATransform3D, CGFloat>] = [\.m11, \.m41]
    for (field, path) in fields.enumerated() {
        for (kind, value) in [CGFloat.infinity, -.infinity, .nan].enumerated() {
            var left = a
            left[keyPath: path] = value
            var right = b
            right[keyPath: path] = value
            r.record("left_\(field)_\(kind)", bits(CATransform3DConcat(left, b)))
            r.record("right_\(field)_\(kind)", bits(CATransform3DConcat(a, right)))
            r.record("both_\(field)_\(kind)", bits(CATransform3DConcat(left, right)))
        }
    }
}
