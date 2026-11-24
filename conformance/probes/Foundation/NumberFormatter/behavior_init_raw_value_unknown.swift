// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_behavior_init_raw_value_unknown(_ r: Recorder) {
    r.record("seven", NumberFormatter.Behavior(rawValue: 7)?.rawValue)
    r.record("thousand", NumberFormatter.Behavior(rawValue: 1000)?.rawValue)
}
