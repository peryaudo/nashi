// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_Progress_twoChildrenOneScope(_ r: Recorder) {
    let parent = Progress(totalUnitCount: 10)
    parent.becomeCurrent(withPendingUnitCount: 4)
    let first = Progress(totalUnitCount: 2)
    let second = Progress(totalUnitCount: 5)
    parent.resignCurrent()
    first.completedUnitCount = 2
    r.record("afterFirst_total", parent.totalUnitCount)
    r.record("afterFirst_completed", parent.completedUnitCount)
    r.record("afterFirst_fraction", parent.fractionCompleted)
    r.record("afterFirst_isIndeterminate", parent.isIndeterminate)
    second.completedUnitCount = 5
    r.record("afterSecond_total", parent.totalUnitCount)
    r.record("afterSecond_completed", parent.completedUnitCount)
    r.record("afterSecond_fraction", parent.fractionCompleted)
    r.record("afterSecond_isIndeterminate", parent.isIndeterminate)
    r.record("first_total", first.totalUnitCount)
    r.record("first_completed", first.completedUnitCount)
    r.record("first_fraction", first.fractionCompleted)
    r.record("first_isIndeterminate", first.isIndeterminate)
    r.record("second_total", second.totalUnitCount)
    r.record("second_completed", second.completedUnitCount)
    r.record("second_fraction", second.fractionCompleted)
    r.record("second_isIndeterminate", second.isIndeterminate)
}
