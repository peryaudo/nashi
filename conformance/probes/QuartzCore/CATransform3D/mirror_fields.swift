// SPDX-License-Identifier: Apache-2.0
import QuartzCore
import ProbeKit

func probe_QuartzCore_CATransform3D_mirror_fields(_ r: Recorder) {
    let mirror = Mirror(reflecting: CATransform3D(m11: 21, m12: 2, m13: 3, m14: 4, m21: 5, m22: 26, m23: 7, m24: 8, m31: 9, m32: 10, m33: 31, m34: 12, m41: 13, m42: 14, m43: 15, m44: 36))
    r.record("labels", mirror.children.map { $0.label ?? "" })
    r.record("style", String(describing: mirror.displayStyle))
    r.record("childTypes", mirror.children.map { String(describing: type(of: $0.value)) })
    r.record("isCGFloat", mirror.children.map { $0.value is CGFloat })
}
