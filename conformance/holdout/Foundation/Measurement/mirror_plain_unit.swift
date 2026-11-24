// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_mirror_plain_unit(_ r: Recorder) {
    let unit = Unit(symbol: "token")
    let mirror = Mirror(reflecting: Measurement(value: -2, unit: unit))
    let child = mirror.children.first { $0.label == "unit" }?.value as? Unit
    r.record("labels", mirror.children.map { $0.label ?? "<none>" })
    r.record("value", mirror.children.first { $0.label == "value" }?.value as? Double)
    r.record("unitIdentical", child === unit)
    r.record("isStruct", mirror.displayStyle == .struct)
}
