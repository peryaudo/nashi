// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_Behavior_raw_values(_ r: Recorder) {
    r.record("default", DateFormatter.Behavior.default.rawValue)
    r.record("behavior10_4", DateFormatter.Behavior.behavior10_4.rawValue)
}
