// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_Progress_zeroTotalPositiveParentPartialChild(_ r: Recorder) {
    let parent = Progress(totalUnitCount: 0)
    parent.completedUnitCount = 1
    parent.becomeCurrent(withPendingUnitCount: 4)
    let child = Progress(totalUnitCount: 4)
    parent.resignCurrent()
    child.completedUnitCount = 2
    r.record("parent_total", parent.totalUnitCount)
    r.record("parent_completed", parent.completedUnitCount)
    r.record("parent_fraction", parent.fractionCompleted)
    r.record("parent_isIndeterminate", parent.isIndeterminate)
    r.record("child_total", child.totalUnitCount)
    r.record("child_completed", child.completedUnitCount)
    r.record("child_fraction", child.fractionCompleted)
    r.record("child_isIndeterminate", child.isIndeterminate)
}
