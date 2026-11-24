// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_stride_through_by(_ r: Recorder) {
    let start = Date(timeIntervalSinceReferenceDate: 0)
    let end = Date(timeIntervalSinceReferenceDate: 100)
    r.record("values", stride(from: start, through: end, by: 25).map { $0.timeIntervalSinceReferenceDate })
}
