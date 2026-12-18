// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_garden_spruce_shelter(_ r: Recorder) {
    let value: CGRect = CGRect(x: 3.0, y: -4.0, width: 4, height: 5)
    let mirror = Mirror(reflecting: value)
    r.record("labels", mirror.children.map { $0.label ?? "" })
    r.record("types", mirror.children.map { String(reflecting: type(of: $0.value)) })
    r.record("style", String(describing: mirror.displayStyle))
    r.record("subject", String(reflecting: mirror.subjectType))
}
