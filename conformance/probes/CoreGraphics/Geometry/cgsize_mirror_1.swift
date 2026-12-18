// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_cgsize_mirror_1(_ r: Recorder) {
    let value = CGSize(width: 1.23456789, height: -0.000012345)
    let mirror = Mirror(reflecting: value)
    r.record("labels", mirror.children.map { $0.label ?? "" })
    r.record("types", mirror.children.map { String(reflecting: type(of: $0.value)) })
    r.record("style", String(describing: mirror.displayStyle))
    r.record("subject", String(reflecting: mirror.subjectType))
}
