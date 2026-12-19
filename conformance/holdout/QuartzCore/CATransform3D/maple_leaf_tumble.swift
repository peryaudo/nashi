// SPDX-License-Identifier: Apache-2.0
import QuartzCore
import ProbeKit

private func values(_ t: CATransform3D) -> [Double] {
    [t.m11, t.m12, t.m13, t.m14, t.m21, t.m22, t.m23, t.m24, t.m31, t.m32, t.m33, t.m34, t.m41, t.m42, t.m43, t.m44].map { Double($0) }
}

func probe_QuartzCore_CATransform3D_maple_leaf_tumble(_ r: Recorder) {
    let fields: [WritableKeyPath<CATransform3D, CGFloat>] = [\.m11, \.m12, \.m13, \.m14, \.m21, \.m22, \.m23, \.m24, \.m31, \.m32, \.m33, \.m34, \.m41, \.m42, \.m43, \.m44]
    let original = CATransform3D(m11: 4, m12: 3, m13: 2, m14: 1, m21: 8, m22: 7, m23: 6, m24: 5, m31: 12, m32: 11, m33: 10, m34: 9, m41: 16, m42: 15, m43: 14, m44: 13)
    for (index, field) in fields.enumerated() {
        var t = original
        t[keyPath: field] = 2.75
        r.record("matrix_\(index)", values(t))
        r.record("read_\(index)", Double(t[keyPath: field]))
    }
    r.record("original", values(original))
}
