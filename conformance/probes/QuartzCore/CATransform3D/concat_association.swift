// SPDX-License-Identifier: Apache-2.0
import QuartzCore
import ProbeKit

private func values(_ t: CATransform3D) -> [Double] {
    [t.m11, t.m12, t.m13, t.m14, t.m21, t.m22, t.m23, t.m24, t.m31, t.m32, t.m33, t.m34, t.m41, t.m42, t.m43, t.m44].map { Double($0) }
}

func probe_QuartzCore_CATransform3D_concat_association(_ r: Recorder) {
    let a = CATransform3D(m11: 21, m12: 2, m13: 3, m14: 4, m21: 5, m22: 26, m23: 7, m24: 8, m31: 9, m32: 10, m33: 31, m34: 12, m41: 13, m42: 14, m43: 15, m44: 36)
    let b = CATransform3D(m11: 4, m12: 3, m13: 2, m14: 1, m21: 8, m22: 7, m23: 6, m24: 5, m31: 12, m32: 11, m33: 10, m34: 9, m41: 16, m42: 15, m43: 14, m44: 13)
    let c = CATransform3DMakeRotation(0.4, 1, 2, 3)
    r.record("left", values(CATransform3DConcat(CATransform3DConcat(a, b), c)))
    r.record("right", values(CATransform3DConcat(a, CATransform3DConcat(b, c))))
}
