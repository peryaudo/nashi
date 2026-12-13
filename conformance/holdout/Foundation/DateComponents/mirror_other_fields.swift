// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_mirror_other_fields(_ r: Recorder) {
    var c = DateComponents(hour: 8, nanosecond: 3, weekOfYear: 20)
    c.isRepeatedDay = false
    let m = Mirror(reflecting: c)
    r.record("children", m.children.map { "\($0.label ?? "?")=\($0.value)" })
    r.record("isStruct", m.displayStyle == .struct)
}
