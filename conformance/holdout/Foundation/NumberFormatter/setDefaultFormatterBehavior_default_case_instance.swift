// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_setDefaultFormatterBehavior_default_case_instance(_ r: Recorder) {
    let before = NumberFormatter.defaultFormatterBehavior()
    NumberFormatter.setDefaultFormatterBehavior(.default)
    let f = NumberFormatter()
    r.record("instanceRawValue", f.formatterBehavior.rawValue)
    NumberFormatter.setDefaultFormatterBehavior(before)
    r.record("restored", NumberFormatter.defaultFormatterBehavior() == before)
}
