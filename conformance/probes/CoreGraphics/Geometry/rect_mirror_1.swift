// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_mirror_1(_ r: Recorder) {
    let value: CGRect = CGRect(x: 1.23456789, y: -0.000123456, width: -3.5, height: 1e30)
    let mirror = Mirror(reflecting: value)
    r.record("labels", mirror.children.map { $0.label ?? "" })
    r.record("types", mirror.children.map { String(reflecting: type(of: $0.value)) })
    r.record("style", String(describing: mirror.displayStyle))
    r.record("subject", String(reflecting: mirror.subjectType))
}
