// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_Behavior_init_rawValue_round_trip(_ r: Recorder) {
    let fromDefault = DateFormatter.Behavior(rawValue: DateFormatter.Behavior.default.rawValue)
    let from10_4 = DateFormatter.Behavior(rawValue: DateFormatter.Behavior.behavior10_4.rawValue)
    r.record("default", fromDefault == .default)
    r.record("behavior10_4", from10_4 == .behavior10_4)
}
