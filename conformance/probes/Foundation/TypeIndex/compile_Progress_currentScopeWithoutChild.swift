// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_Progress_currentScopeWithoutChild(_ r: Recorder) {
    let parent = Progress(totalUnitCount: 10)
    parent.completedUnitCount = 1
    parent.becomeCurrent(withPendingUnitCount: 4)
    parent.resignCurrent()
    r.record("total", parent.totalUnitCount)
    r.record("completed", parent.completedUnitCount)
    r.record("fraction", parent.fractionCompleted)
    r.record("isIndeterminate", parent.isIndeterminate)
}
