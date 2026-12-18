// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_Progress_nestedCurrentScopes(_ r: Recorder) {
    let outer = Progress(totalUnitCount: 20)
    let inner = Progress(totalUnitCount: 10)
    outer.becomeCurrent(withPendingUnitCount: 8)
    inner.becomeCurrent(withPendingUnitCount: 3)
    let innerChild = Progress(totalUnitCount: 2)
    inner.resignCurrent()
    let outerChild = Progress(totalUnitCount: 4)
    outer.resignCurrent()
    innerChild.completedUnitCount = 2
    outerChild.completedUnitCount = 4
    r.record("outer_total", outer.totalUnitCount)
    r.record("outer_completed", outer.completedUnitCount)
    r.record("outer_fraction", outer.fractionCompleted)
    r.record("outer_isIndeterminate", outer.isIndeterminate)
    r.record("inner_total", inner.totalUnitCount)
    r.record("inner_completed", inner.completedUnitCount)
    r.record("inner_fraction", inner.fractionCompleted)
    r.record("inner_isIndeterminate", inner.isIndeterminate)
    r.record("outerChild_total", outerChild.totalUnitCount)
    r.record("outerChild_completed", outerChild.completedUnitCount)
    r.record("outerChild_fraction", outerChild.fractionCompleted)
    r.record("outerChild_isIndeterminate", outerChild.isIndeterminate)
    r.record("innerChild_total", innerChild.totalUnitCount)
    r.record("innerChild_completed", innerChild.completedUnitCount)
    r.record("innerChild_fraction", innerChild.fractionCompleted)
    r.record("innerChild_isIndeterminate", innerChild.isIndeterminate)
}
