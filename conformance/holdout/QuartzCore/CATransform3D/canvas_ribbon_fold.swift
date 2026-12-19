// SPDX-License-Identifier: Apache-2.0
import QuartzCore
import ProbeKit

private func values(_ t: CATransform3D) -> [Double] {
    [t.m11, t.m12, t.m13, t.m14, t.m21, t.m22, t.m23, t.m24, t.m31, t.m32, t.m33, t.m34, t.m41, t.m42, t.m43, t.m44].map { Double($0) }
}

func probe_QuartzCore_CATransform3D_canvas_ribbon_fold(_ r: Recorder) {
    let t = CATransform3D(m11: 3, m12: 6, m13: 9, m14: 12, m21: 15, m22: 18, m23: 21, m24: 24, m31: 27, m32: 30, m33: 33, m34: 36, m41: 39, m42: 42, m43: 45, m44: 48)
    r.record("matrix", values(t))
}
