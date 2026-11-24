// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_behavior_raw_values(_ r: Recorder) {
    r.record("default", NumberFormatter.Behavior.default.rawValue)
    r.record("behavior10_4", NumberFormatter.Behavior.behavior10_4.rawValue)
}
