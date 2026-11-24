// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_behavior_init_raw_value_other(_ r: Recorder) {
    r.record("zero", NumberFormatter.Behavior(rawValue: 0)?.rawValue)
    r.record("1040", NumberFormatter.Behavior(rawValue: 1040)?.rawValue)
    r.record("three", NumberFormatter.Behavior(rawValue: 3)?.rawValue)
}
