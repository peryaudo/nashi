// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_init_current_value_fixed(_ r: Recorder) {
    let date = Date()
    let first = date.timeIntervalSinceReferenceDate
    var later = Date()
    for _ in 0..<1000 { later = Date() }
    r.record("unchanged", date.timeIntervalSinceReferenceDate == first)
    r.record("laterNotEarlier", later >= date)
}
