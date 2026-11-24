// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_stride_negative_step(_ r: Recorder) {
    let start = Date(timeIntervalSinceReferenceDate: 10)
    let end = Date(timeIntervalSinceReferenceDate: -10)
    r.record("values", stride(from: start, to: end, by: -7.5).map { $0.timeIntervalSinceReferenceDate })
}
