// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_Progress_completedAboveTotal(_ r: Recorder) {
    let progress = Progress(totalUnitCount: 10)
    progress.completedUnitCount = 14
    r.record("total", progress.totalUnitCount)
    r.record("completed", progress.completedUnitCount)
    r.record("fraction", progress.fractionCompleted)
    r.record("isIndeterminate", progress.isIndeterminate)
}
