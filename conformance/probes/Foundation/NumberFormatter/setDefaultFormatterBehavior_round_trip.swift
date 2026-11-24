// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_setDefaultFormatterBehavior_round_trip(_ r: Recorder) {
    let before = NumberFormatter.defaultFormatterBehavior()
    NumberFormatter.setDefaultFormatterBehavior(.behavior10_4)
    r.record("is10_4", NumberFormatter.defaultFormatterBehavior() == .behavior10_4)
    NumberFormatter.setDefaultFormatterBehavior(before)
    r.record("restored", NumberFormatter.defaultFormatterBehavior() == before)
}
