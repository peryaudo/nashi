// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_Progress_parentCompletedCountWhilePartial(_ r: Recorder) {
    let parent = Progress(totalUnitCount: 10)
    parent.completedUnitCount = 1
    parent.becomeCurrent(withPendingUnitCount: 4)
    let child = Progress(totalUnitCount: 4)
    parent.resignCurrent()
    child.completedUnitCount = 2
    r.record("before_total", parent.totalUnitCount)
    r.record("before_completed", parent.completedUnitCount)
    r.record("before_fraction", parent.fractionCompleted)
    r.record("before_isIndeterminate", parent.isIndeterminate)

    parent.completedUnitCount = 2
    r.record("after_total", parent.totalUnitCount)
    r.record("after_completed", parent.completedUnitCount)
    r.record("after_fraction", parent.fractionCompleted)
    r.record("after_isIndeterminate", parent.isIndeterminate)
    r.record("child_total", child.totalUnitCount)
    r.record("child_completed", child.completedUnitCount)
    r.record("child_fraction", child.fractionCompleted)
    r.record("child_isIndeterminate", child.isIndeterminate)

    child.completedUnitCount = 4
    r.record("afterChildChange_total", parent.totalUnitCount)
    r.record("afterChildChange_completed", parent.completedUnitCount)
    r.record("afterChildChange_fraction", parent.fractionCompleted)
    r.record("afterChildChange_isIndeterminate", parent.isIndeterminate)
}
