// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_mirror_child_values(_ r: Recorder) {
    let mirror = Mirror(reflecting: Date(timeIntervalSinceReferenceDate: 12.5))
    let first = mirror.children.first?.value
    r.record("firstIsDouble", first is Double)
    r.record("firstAsDouble", first as? Double)
    r.record("firstIsString", first is String)
    r.record("firstAsString", first as? String)
}
