// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_defaultFormatterBehavior_set_behavior10_4(_ r: Recorder) {
    let before = NumberFormatter.defaultFormatterBehavior()
    NumberFormatter.setDefaultFormatterBehavior(.behavior10_4)
    let f = NumberFormatter()
    r.record("instance", f.formatterBehavior.rawValue)
    r.record("class", NumberFormatter.defaultFormatterBehavior().rawValue)
    NumberFormatter.setDefaultFormatterBehavior(before)
    r.record("restored", NumberFormatter.defaultFormatterBehavior() == before)
}
