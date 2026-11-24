// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_defaultFormatterBehavior_stable(_ r: Recorder) {
    let first = NumberFormatter.defaultFormatterBehavior()
    _ = NumberFormatter()
    let second = NumberFormatter.defaultFormatterBehavior()
    r.record("same", first == second)
}
