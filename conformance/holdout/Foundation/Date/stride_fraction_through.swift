// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_stride_fraction_through(_ r: Recorder) {
    let start = Date(timeIntervalSinceReferenceDate: 0)
    let end = Date(timeIntervalSinceReferenceDate: 0.7)
    let dates = stride(from: start, through: end, by: 0.1).map { $0 }
    r.record("count", dates.count)
    r.record("seventhIsProduct", dates.count > 6 && dates[6].timeIntervalSinceReferenceDate == 6 * 0.1)
    r.record("lastIsEnd", dates.last == end)
}
