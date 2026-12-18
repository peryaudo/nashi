// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_Progress_negativePendingWithChild(_ r: Recorder) {
    let parent = Progress(totalUnitCount: 10)
    parent.completedUnitCount = 1
    parent.becomeCurrent(withPendingUnitCount: -4)
    let child = Progress(totalUnitCount: 4)
    parent.resignCurrent()
    child.completedUnitCount = 2
    r.record("partial_total", parent.totalUnitCount)
    r.record("partial_completed", parent.completedUnitCount)
    r.record("partial_fraction", parent.fractionCompleted)
    r.record("partial_isIndeterminate", parent.isIndeterminate)

    child.completedUnitCount = 4
    r.record("finished_total", parent.totalUnitCount)
    r.record("finished_completed", parent.completedUnitCount)
    r.record("finished_fraction", parent.fractionCompleted)
    r.record("finished_isIndeterminate", parent.isIndeterminate)
    r.record("child_total", child.totalUnitCount)
    r.record("child_completed", child.completedUnitCount)
    r.record("child_fraction", child.fractionCompleted)
    r.record("child_isIndeterminate", child.isIndeterminate)
}
