// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_init_current_ordered(_ r: Recorder) {
    let first = Date()
    let second = Date()
    r.record("secondNotEarlier", second >= first)
    r.record("finite", first.timeIntervalSinceReferenceDate.isFinite)
}
