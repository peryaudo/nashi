// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_defaultFormatterBehavior_set_other_value(_ r: Recorder) {
    let before = DateFormatter.defaultFormatterBehavior
    defer { DateFormatter.defaultFormatterBehavior = before }
    let other: DateFormatter.Behavior = before == .default ? .behavior10_4 : .default
    DateFormatter.defaultFormatterBehavior = other
    let readBack = DateFormatter.defaultFormatterBehavior
    let fresh = DateFormatter().formatterBehavior
    r.record("assignedRawValue", other.rawValue)
    r.record("readBackRawValue", readBack.rawValue)
    r.record("newFormatterRawValue", fresh.rawValue)
}
