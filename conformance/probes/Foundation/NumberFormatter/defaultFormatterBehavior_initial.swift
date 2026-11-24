// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_defaultFormatterBehavior_initial(_ r: Recorder) {
    let behavior = NumberFormatter.defaultFormatterBehavior()
    r.record("rawValue", behavior.rawValue)
    r.record("is10_4", behavior == .behavior10_4)
}
