// SPDX-License-Identifier: Apache-2.0
import QuartzCore
import ProbeKit

private func values(_ t: CATransform3D) -> [Double] {
    [t.m11, t.m12, t.m13, t.m14, t.m21, t.m22, t.m23, t.m24, t.m31, t.m32, t.m33, t.m34, t.m41, t.m42, t.m43, t.m44].map { Double($0) }
}

private func bits(_ t: CATransform3D) -> [String] {
    values(t).map { $0.isNaN ? "nan" : String($0.bitPattern, radix: 16) }
}

func probe_QuartzCore_CATransform3D_make_affine_special(_ r: Recorder) {
    let t = CATransform3DMakeAffineTransform(CGAffineTransform(a: -0.0, b: .nan, c: .infinity, d: -.infinity, tx: -0.0, ty: 7))
    r.record("matrix", values(t))
    r.record("bits", bits(t))
}
