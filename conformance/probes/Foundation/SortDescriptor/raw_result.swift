// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_SortDescriptor_raw_result(_ r: Recorder) {
    let inputs = [-1, 0, 1] + [2, Int.min, Int.max]
    r.record("raw", inputs.map { ComparisonResult(rawValue: $0)?.rawValue })
}
