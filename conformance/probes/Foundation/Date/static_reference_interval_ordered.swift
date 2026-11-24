// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_static_reference_interval_ordered(_ r: Recorder) {
    let first = Date.timeIntervalSinceReferenceDate
    let second = Date.timeIntervalSinceReferenceDate
    r.record("secondNotSmaller", second >= first)
    r.record("finite", first.isFinite)
}
