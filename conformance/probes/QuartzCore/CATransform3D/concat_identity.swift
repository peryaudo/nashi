// SPDX-License-Identifier: Apache-2.0
import QuartzCore
import ProbeKit

private func values(_ t: CATransform3D) -> [Double] {
    [t.m11, t.m12, t.m13, t.m14, t.m21, t.m22, t.m23, t.m24, t.m31, t.m32, t.m33, t.m34, t.m41, t.m42, t.m43, t.m44].map { Double($0) }
}

private func bits(_ t: CATransform3D) -> [String] {
    values(t).map { $0.isNaN ? "nan" : String($0.bitPattern, radix: 16) }
}

func probe_QuartzCore_CATransform3D_concat_identity(_ r: Recorder) {
    var special = CATransform3D(m11: 21, m12: 2, m13: 3, m14: 4, m21: 5, m22: 26, m23: 7, m24: 8, m31: 9, m32: 10, m33: 31, m34: 12, m41: 13, m42: 14, m43: 15, m44: 36)
    special.m11 = -0.0
    special.m33 = .infinity
    let inputs = [CATransform3D(m11: 21, m12: 2, m13: 3, m14: 4, m21: 5, m22: 26, m23: 7, m24: 8, m31: 9, m32: 10, m33: 31, m34: 12, m41: 13, m42: 14, m43: 15, m44: 36), special]
    for (index, t) in inputs.enumerated() {
        r.record("leftMatrix_\(index)", values(CATransform3DConcat(CATransform3DIdentity, t)))
        r.record("rightMatrix_\(index)", values(CATransform3DConcat(t, CATransform3DIdentity)))
        r.record("left_\(index)", bits(CATransform3DConcat(CATransform3DIdentity, t)))
        r.record("right_\(index)", bits(CATransform3DConcat(t, CATransform3DIdentity)))
    }
}
