// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_defaultFormatterBehavior_unaffected_by_instance(_ r: Recorder) {
    let before = NumberFormatter.defaultFormatterBehavior()
    let f = NumberFormatter()
    f.formatterBehavior = .default
    r.record("same", NumberFormatter.defaultFormatterBehavior() == before)
}
