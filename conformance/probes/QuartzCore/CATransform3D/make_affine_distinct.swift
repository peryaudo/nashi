// SPDX-License-Identifier: Apache-2.0
import QuartzCore
import ProbeKit

private func values(_ t: CATransform3D) -> [Double] {
    [t.m11, t.m12, t.m13, t.m14, t.m21, t.m22, t.m23, t.m24, t.m31, t.m32, t.m33, t.m34, t.m41, t.m42, t.m43, t.m44].map { Double($0) }
}

func probe_QuartzCore_CATransform3D_make_affine_distinct(_ r: Recorder) {
    let t = CATransform3DMakeAffineTransform(CGAffineTransform(a: 2, b: 3, c: 5, d: 7, tx: 11, ty: 13))
    r.record("matrix", values(t))
}
