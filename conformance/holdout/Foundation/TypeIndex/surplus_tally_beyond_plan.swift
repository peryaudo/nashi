// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_surplus_tally_beyond_plan(_ r: Recorder) {
    let progress = Progress(totalUnitCount: 8)
    progress.completedUnitCount = 13
    r.record("total", progress.totalUnitCount)
    r.record("completed", progress.completedUnitCount)
    r.record("fraction", progress.fractionCompleted)
    r.record("isIndeterminate", progress.isIndeterminate)
}
