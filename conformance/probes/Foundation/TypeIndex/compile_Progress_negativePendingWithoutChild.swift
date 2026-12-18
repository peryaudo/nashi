// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_Progress_negativePendingWithoutChild(_ r: Recorder) {
    let parent = Progress(totalUnitCount: 10)
    parent.completedUnitCount = 1
    parent.becomeCurrent(withPendingUnitCount: -4)
    parent.resignCurrent()
    r.record("parent_total", parent.totalUnitCount)
    r.record("parent_completed", parent.completedUnitCount)
    r.record("parent_fraction", parent.fractionCompleted)
    r.record("parent_isIndeterminate", parent.isIndeterminate)
}
