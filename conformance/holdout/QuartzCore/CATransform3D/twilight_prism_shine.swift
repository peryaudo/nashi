// SPDX-License-Identifier: Apache-2.0
import QuartzCore
import ProbeKit

private func values(_ t: CATransform3D) -> [Double] {
    [t.m11, t.m12, t.m13, t.m14, t.m21, t.m22, t.m23, t.m24, t.m31, t.m32, t.m33, t.m34, t.m41, t.m42, t.m43, t.m44].map { Double($0) }
}

private func bits(_ t: CATransform3D) -> [String] {
    values(t).map { $0.isNaN ? "nan" : String($0.bitPattern, radix: 16) }
}

func probe_QuartzCore_CATransform3D_twilight_prism_shine(_ r: Recorder) {
    let t = CATransform3DRotate(CATransform3D(m11: 4, m12: 3, m13: 2, m14: 1, m21: 8, m22: 7, m23: 6, m24: 5, m31: 12, m32: 11, m33: 10, m34: 9, m41: 16, m42: 15, m43: 14, m44: 13), 1.2, 0, 0, 0)
    r.record("matrix", values(t))
    r.record("bits", bits(t))
}
