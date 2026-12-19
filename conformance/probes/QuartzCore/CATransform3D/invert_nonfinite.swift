// SPDX-License-Identifier: Apache-2.0
import QuartzCore
import ProbeKit

private func values(_ t: CATransform3D) -> [Double] {
    [t.m11, t.m12, t.m13, t.m14, t.m21, t.m22, t.m23, t.m24, t.m31, t.m32, t.m33, t.m34, t.m41, t.m42, t.m43, t.m44].map { Double($0) }
}

func probe_QuartzCore_CATransform3D_invert_nonfinite(_ r: Recorder) {
    let fields: [WritableKeyPath<CATransform3D, CGFloat>] = [\.m11, \.m34, \.m41]
    for (index, field) in fields.enumerated() {
        for (kind, value) in ([CGFloat.nan, CGFloat.infinity]).enumerated() {
            var t = CATransform3D(m11: 21, m12: 2, m13: 3, m14: 4, m21: 5, m22: 26, m23: 7, m24: 8, m31: 9, m32: 10, m33: 31, m34: 12, m41: 13, m42: 14, m43: 15, m44: 36)
            t[keyPath: field] = value
            r.record("matrix_\(index)_\(kind)", values(CATransform3DInvert(t)))
        }
    }
}
