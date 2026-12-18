// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_empty_budget_with_effort(_ r: Recorder) {
    let progress = Progress(totalUnitCount: 0)
    progress.completedUnitCount = 5
    r.record("total", progress.totalUnitCount)
    r.record("completed", progress.completedUnitCount)
    r.record("fraction", progress.fractionCompleted)
    r.record("isIndeterminate", progress.isIndeterminate)
}
