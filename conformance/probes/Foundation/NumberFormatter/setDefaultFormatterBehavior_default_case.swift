// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_setDefaultFormatterBehavior_default_case(_ r: Recorder) {
    let before = NumberFormatter.defaultFormatterBehavior()
    NumberFormatter.setDefaultFormatterBehavior(.default)
    r.record("rawValue", NumberFormatter.defaultFormatterBehavior().rawValue)
    NumberFormatter.setDefaultFormatterBehavior(before)
}
