// SPDX-License-Identifier: Apache-2.0
import QuartzCore
import ProbeKit

private func values(_ t: CATransform3D) -> [Double] {
    [t.m11, t.m12, t.m13, t.m14, t.m21, t.m22, t.m23, t.m24, t.m31, t.m32, t.m33, t.m34, t.m41, t.m42, t.m43, t.m44].map { Double($0) }
}

private func bits(_ t: CATransform3D) -> [String] {
    values(t).map { $0.isNaN ? "nan" : String($0.bitPattern, radix: 16) }
}

func probe_QuartzCore_CATransform3D_rotate_nonfinite_zero_angle(_ r: Recorder) {
    var affine = CATransform3DMakeAffineTransform(CGAffineTransform(a: 2, b: -0.0, c: 5, d: 7, tx: 11, ty: 13))
    affine.m11 = .infinity
    affine.m41 = .nan
    var spatial = affine
    spatial.m31 = -.infinity
    spatial.m34 = 0.25
    let axes: [(CGFloat, CGFloat, CGFloat)] = [(0, 0, 0), (0, 0, 1), (1, 2, 3)]
    for (index, source) in [affine, spatial].enumerated() {
        r.record("source_\(index)", bits(source))
        for (axis, vector) in axes.enumerated() {
            for (sign, angle) in [CGFloat.zero, -0.0].enumerated() {
                let t = CATransform3DRotate(source, angle, vector.0, vector.1, vector.2)
                r.record("matrix_\(index)_\(axis)_\(sign)", bits(t))
            }
        }
    }
}
