// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_range_nan_lower_bound(_ r: Recorder) {
    let range = Date(timeIntervalSinceReferenceDate: .nan)..<Date(timeIntervalSinceReferenceDate: 10)
    r.record("isEmpty", range.isEmpty)
    r.record("containsFive", range.contains(Date(timeIntervalSinceReferenceDate: 5)))
}
