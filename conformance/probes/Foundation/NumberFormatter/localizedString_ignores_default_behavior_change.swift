// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_localizedString_ignores_default_behavior_change(_ r: Recorder) {
    let before = NumberFormatter.defaultFormatterBehavior()
    let first = NumberFormatter.localizedString(from: 1234.5, number: .decimal)
    NumberFormatter.setDefaultFormatterBehavior(.behavior10_4)
    let second = NumberFormatter.localizedString(from: 1234.5, number: .decimal)
    NumberFormatter.setDefaultFormatterBehavior(before)
    r.record("same", first == second)
}
