// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_vacant_allocation_returns_work(_ r: Recorder) {
    let parent = Progress(totalUnitCount: 20)
    parent.completedUnitCount = 2
    parent.becomeCurrent(withPendingUnitCount: 7)
    parent.resignCurrent()
    r.record("total", parent.totalUnitCount)
    r.record("completed", parent.completedUnitCount)
    r.record("fraction", parent.fractionCompleted)
    r.record("isIndeterminate", parent.isIndeterminate)
}
