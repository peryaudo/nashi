// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_behavior_init_raw_value(_ r: Recorder) {
    r.record("defaultRoundTrip", NumberFormatter.Behavior(rawValue: NumberFormatter.Behavior.default.rawValue) == NumberFormatter.Behavior.default)
    r.record("10_4RoundTrip", NumberFormatter.Behavior(rawValue: NumberFormatter.Behavior.behavior10_4.rawValue) == .behavior10_4)
}
