// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_now_value_fixed(_ r: Recorder) {
    let now = Date.now
    let first = now.timeIntervalSinceReferenceDate
    var later = Date.now
    for _ in 0..<1000 { later = Date.now }
    r.record("unchanged", now.timeIntervalSinceReferenceDate == first)
    r.record("laterNotEarlier", later >= now)
}
