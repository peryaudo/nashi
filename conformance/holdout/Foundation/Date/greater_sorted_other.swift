// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_greater_sorted_other(_ r: Recorder) {
    let earlier = Date(timeIntervalSince1970: -5)
    let later = Date(timeIntervalSince1970: 5)
    r.record("laterGreaterThanEarlier", later > earlier)
    r.record("laterGreaterThanItself", later > later)
    r.record("laterLessOrEqualEarlier", later <= earlier)
    r.record("earlierGreaterOrEqualLater", earlier >= later)
    let dates = [2.5, -1, 1e9, -1e9, 0].map { Date(timeIntervalSince1970: $0) }
    r.record("descending", dates.sorted(by: >).map { $0.timeIntervalSince1970 })
    r.record("max", dates.max()?.timeIntervalSince1970)
}
