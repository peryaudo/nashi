// SPDX-License-Identifier: Apache-2.0
import QuartzCore
import ProbeKit

func probe_QuartzCore_CATransform3D_identity_each_field(_ r: Recorder) {
    let fields: [WritableKeyPath<CATransform3D, CGFloat>] = [\.m11, \.m12, \.m13, \.m14, \.m21, \.m22, \.m23, \.m24, \.m31, \.m32, \.m33, \.m34, \.m41, \.m42, \.m43, \.m44]
    let original = CATransform3DIdentity
    for (index, field) in fields.enumerated() {
        var t = original
        t[keyPath: field] = t[keyPath: field].nextUp
        r.record("field_\(index)", CATransform3DIsIdentity(t))
    }
}
