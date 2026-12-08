// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_closed_range_nan_upper_bound(_ r: Recorder) {
    let range = Date(timeIntervalSinceReferenceDate: 0)...Date(timeIntervalSinceReferenceDate: .nan)
    r.record("containsFive", range.contains(Date(timeIntervalSinceReferenceDate: 5)))
    r.record("containsMinusOne", range.contains(Date(timeIntervalSinceReferenceDate: -1)))
}
