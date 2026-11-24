// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_behavior_init_raw_value_assigned(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    if let behavior = NumberFormatter.Behavior(rawValue: NumberFormatter.Behavior.behavior10_4.rawValue) {
        f.formatterBehavior = behavior
    }
    r.record("is10_4", f.formatterBehavior == .behavior10_4)
}
