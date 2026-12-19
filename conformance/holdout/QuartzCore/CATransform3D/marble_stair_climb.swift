// SPDX-License-Identifier: Apache-2.0
import QuartzCore
import ProbeKit

private func values(_ t: CATransform3D) -> [Double] {
    [t.m11, t.m12, t.m13, t.m14, t.m21, t.m22, t.m23, t.m24, t.m31, t.m32, t.m33, t.m34, t.m41, t.m42, t.m43, t.m44].map { Double($0) }
}

private func bits(_ t: CATransform3D) -> [String] {
    values(t).map { $0.isNaN ? "nan" : String($0.bitPattern, radix: 16) }
}

func probe_QuartzCore_CATransform3D_marble_stair_climb(_ r: Recorder) {
    let t = CATransform3DInvert(CATransform3D(m11: 4, m12: 1, m13: 2, m14: 3, m21: 2, m22: 8, m23: 1, m24: 0, m31: 1, m32: 2, m33: 9, m34: 1, m41: 3, m42: 2, m43: 1, m44: 12))
    r.record("matrix", values(t))
    r.record("bits", bits(t))
}
