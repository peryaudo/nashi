// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_implicit_two_children(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: 100)
    p.becomeCurrent(withPendingUnitCount: 100)
    let a = Progress(totalUnitCount: 10)
    let b = Progress(totalUnitCount: 10)
    p.resignCurrent()
    b.completedUnitCount = 10
    r.record("secondFraction", p.fractionCompleted)
    r.record("secondCompleted", p.completedUnitCount)
    a.completedUnitCount = 10
    r.record("bothFraction", p.fractionCompleted)
    r.record("bothCompleted", p.completedUnitCount)
}
