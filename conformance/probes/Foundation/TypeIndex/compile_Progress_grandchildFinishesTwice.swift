// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_Progress_grandchildFinishesTwice(_ r: Recorder) {
    let parent = Progress(totalUnitCount: 10)
    parent.completedUnitCount = 1
    parent.becomeCurrent(withPendingUnitCount: 4)
    let middle = Progress(totalUnitCount: 4)
    parent.resignCurrent()
    middle.becomeCurrent(withPendingUnitCount: 4)
    let grandchild = Progress(totalUnitCount: 4)
    middle.resignCurrent()

    grandchild.completedUnitCount = 4
    r.record("first_parent_total", parent.totalUnitCount)
    r.record("first_parent_completed", parent.completedUnitCount)
    r.record("first_parent_fraction", parent.fractionCompleted)
    r.record("first_parent_isIndeterminate", parent.isIndeterminate)
    r.record("first_middle_total", middle.totalUnitCount)
    r.record("first_middle_completed", middle.completedUnitCount)
    r.record("first_middle_fraction", middle.fractionCompleted)
    r.record("first_middle_isIndeterminate", middle.isIndeterminate)
    r.record("first_grandchild_total", grandchild.totalUnitCount)
    r.record("first_grandchild_completed", grandchild.completedUnitCount)
    r.record("first_grandchild_fraction", grandchild.fractionCompleted)
    r.record("first_grandchild_isIndeterminate", grandchild.isIndeterminate)

    grandchild.completedUnitCount = 2
    r.record("reduced_parent_total", parent.totalUnitCount)
    r.record("reduced_parent_completed", parent.completedUnitCount)
    r.record("reduced_parent_fraction", parent.fractionCompleted)
    r.record("reduced_parent_isIndeterminate", parent.isIndeterminate)
    r.record("reduced_middle_total", middle.totalUnitCount)
    r.record("reduced_middle_completed", middle.completedUnitCount)
    r.record("reduced_middle_fraction", middle.fractionCompleted)
    r.record("reduced_middle_isIndeterminate", middle.isIndeterminate)
    r.record("reduced_grandchild_total", grandchild.totalUnitCount)
    r.record("reduced_grandchild_completed", grandchild.completedUnitCount)
    r.record("reduced_grandchild_fraction", grandchild.fractionCompleted)
    r.record("reduced_grandchild_isIndeterminate", grandchild.isIndeterminate)

    grandchild.completedUnitCount = 4
    r.record("second_parent_total", parent.totalUnitCount)
    r.record("second_parent_completed", parent.completedUnitCount)
    r.record("second_parent_fraction", parent.fractionCompleted)
    r.record("second_parent_isIndeterminate", parent.isIndeterminate)
    r.record("second_middle_total", middle.totalUnitCount)
    r.record("second_middle_completed", middle.completedUnitCount)
    r.record("second_middle_fraction", middle.fractionCompleted)
    r.record("second_middle_isIndeterminate", middle.isIndeterminate)
    r.record("second_grandchild_total", grandchild.totalUnitCount)
    r.record("second_grandchild_completed", grandchild.completedUnitCount)
    r.record("second_grandchild_fraction", grandchild.fractionCompleted)
    r.record("second_grandchild_isIndeterminate", grandchild.isIndeterminate)
}
