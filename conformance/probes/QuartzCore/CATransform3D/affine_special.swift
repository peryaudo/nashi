// SPDX-License-Identifier: Apache-2.0
import QuartzCore
import ProbeKit

func probe_QuartzCore_CATransform3D_affine_special(_ r: Recorder) {
    var t = CATransform3DIdentity
    t.m13 = -0.0
    r.record("negativeZero", CATransform3DIsAffine(t))
    t.m11 = .nan
    r.record("freeNaN", CATransform3DIsAffine(t))
    t.m11 = 1
    t.m13 = .nan
    r.record("fixedNaN", CATransform3DIsAffine(t))
    let double = CATransform3D(m11: 2, m12: 0, m13: 0, m14: 0, m21: 0, m22: 2, m23: 0, m24: 0, m31: 0, m32: 0, m33: 2, m34: 0, m41: 0, m42: 0, m43: 0, m44: 2)
    r.record("homogeneous", CATransform3DIsAffine(double))
}
