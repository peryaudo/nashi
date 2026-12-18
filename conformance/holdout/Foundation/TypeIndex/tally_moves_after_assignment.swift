// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_tally_moves_after_assignment(_ r: Recorder) {
    let progress = Progress(totalUnitCount: 18)
    progress.completedUnitCount = 4
    progress.totalUnitCount = 8
    r.record("total", progress.totalUnitCount)
    r.record("completed", progress.completedUnitCount)
    r.record("fraction", progress.fractionCompleted)
}
