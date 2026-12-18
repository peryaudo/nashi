// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_surplus_credit_revisited(_ r: Recorder) {
    let parent = Progress(totalUnitCount: 20)
    parent.completedUnitCount = 2
    parent.becomeCurrent(withPendingUnitCount: 6)
    let child = Progress(totalUnitCount: 5)
    parent.resignCurrent()
    child.completedUnitCount = 5
    r.record("before_total", parent.totalUnitCount)
    r.record("before_completed", parent.completedUnitCount)
    r.record("before_fraction", parent.fractionCompleted)
    r.record("before_isIndeterminate", parent.isIndeterminate)

    child.completedUnitCount = 7
    r.record("after_total", parent.totalUnitCount)
    r.record("after_completed", parent.completedUnitCount)
    r.record("after_fraction", parent.fractionCompleted)
    r.record("after_isIndeterminate", parent.isIndeterminate)
    r.record("child_total", child.totalUnitCount)
    r.record("child_completed", child.completedUnitCount)
    r.record("child_fraction", child.fractionCompleted)
    r.record("child_isIndeterminate", child.isIndeterminate)
}
