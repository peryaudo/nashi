// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_Progress_unitCounts(_ r: Recorder) {
    let progress = Progress(totalUnitCount: 12)
    progress.completedUnitCount = 3
    progress.totalUnitCount = 6
    r.record("total", progress.totalUnitCount)
    r.record("completed", progress.completedUnitCount)
    r.record("fraction", progress.fractionCompleted)
}
