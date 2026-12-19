// SPDX-License-Identifier: Apache-2.0
import QuartzCore
import ProbeKit

private func values(_ t: CATransform3D) -> [Double] {
    [t.m11, t.m12, t.m13, t.m14, t.m21, t.m22, t.m23, t.m24, t.m31, t.m32, t.m33, t.m34, t.m41, t.m42, t.m43, t.m44].map { Double($0) }
}

private func bits(_ t: CATransform3D) -> [String] {
    values(t).map { $0.isNaN ? "nan" : String($0.bitPattern, radix: 16) }
}

func probe_QuartzCore_CATransform3D_field_boundary(_ r: Recorder) {
    let fields: [WritableKeyPath<CATransform3D, CGFloat>] = [\.m11, \.m12, \.m13, \.m14, \.m21, \.m22, \.m23, \.m24, \.m31, \.m32, \.m33, \.m34, \.m41, \.m42, \.m43, \.m44]
    let original = CATransform3DIdentity
    for (index, field) in fields.enumerated() {
        var t = original
        t[keyPath: field] = -0.0
        r.record("matrix_\(index)", values(t))
        r.record("read_\(index)", Double(t[keyPath: field]))
        r.record("bits_\(index)", bits(t))
    }
    r.record("original", values(original))
}
