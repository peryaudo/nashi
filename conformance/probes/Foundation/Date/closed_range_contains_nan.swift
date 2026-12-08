// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_closed_range_contains_nan(_ r: Recorder) {
    let range = Date(timeIntervalSinceReferenceDate: 0)...Date(timeIntervalSinceReferenceDate: 10)
    let undefined = Date(timeIntervalSinceReferenceDate: .nan)
    r.record("contains", range.contains(undefined))
    r.record("pattern", range ~= undefined)
}
