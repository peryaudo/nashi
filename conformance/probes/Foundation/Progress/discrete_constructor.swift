// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_discrete_constructor(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: 20)
    p.becomeCurrent(withPendingUnitCount: 7)
    let c = Progress.discreteProgress(totalUnitCount: 10)
    p.resignCurrent()
    r.record("initial", c.totalUnitCount)
    c.totalUnitCount = 10
    c.completedUnitCount = 5
    r.record("parent", p.fractionCompleted)
}
