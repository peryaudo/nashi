// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_stride_to_by(_ r: Recorder) {
    let start = Date(timeIntervalSinceReferenceDate: 0)
    let end = Date(timeIntervalSinceReferenceDate: 100)
    r.record("values", stride(from: start, to: end, by: 25).map { $0.timeIntervalSinceReferenceDate })
}
