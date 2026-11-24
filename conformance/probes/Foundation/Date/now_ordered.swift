// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_now_ordered(_ r: Recorder) {
    let first = Date.now
    let second = Date.now
    r.record("secondNotEarlier", second >= first)
    r.record("finite", first.timeIntervalSinceReferenceDate.isFinite)
}
