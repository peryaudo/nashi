// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_stride_empty(_ r: Recorder) {
    let start = Date(timeIntervalSinceReferenceDate: 10)
    let end = Date(timeIntervalSinceReferenceDate: -10)
    r.record("wrongDirectionCount", stride(from: start, to: end, by: 5).map { $0.timeIntervalSinceReferenceDate }.count)
    r.record("sameBoundsToCount", stride(from: start, to: start, by: 5).map { $0.timeIntervalSinceReferenceDate }.count)
    r.record("sameBoundsThroughCount", stride(from: start, through: start, by: 5).map { $0.timeIntervalSinceReferenceDate }.count)
}
