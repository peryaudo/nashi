// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_numeric_ratio_encodings(_ r: Recorder) {
    let cases: [(Int64, Int64)] = [(9, 2), (11, 4), (13, 3), (Int64.max, 1), (Int64.max, Int64.max / 3), (Int64.max, Int64.max - 1)]
    for (index, pair) in cases.enumerated() {
        let p = Progress.discreteProgress(totalUnitCount: pair.0)
        p.completedUnitCount = pair.1
        r.record("bits" + String(index), String(p.fractionCompleted.bitPattern, radix: 16))
    }
}
