// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_defaultFormatterBehavior_stable_across_reads(_ r: Recorder) {
    let first = DateFormatter.defaultFormatterBehavior
    _ = DateFormatter()
    let second = DateFormatter.defaultFormatterBehavior
    r.record("equal", first == second)
    r.record("is10_4", second == .behavior10_4)
}
