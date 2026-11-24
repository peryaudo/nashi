// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_Behavior_init_rawValue_unlisted(_ r: Recorder) {
    let raw = DateFormatter.Behavior.behavior10_4.rawValue + 1
    let behavior = DateFormatter.Behavior(rawValue: raw)
    r.record("isNil", behavior == nil)
    r.record("keepsRawValue", behavior?.rawValue == raw)
}
