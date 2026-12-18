// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_standalone_inside_scope(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: 30)
    p.becomeCurrent(withPendingUnitCount: 9)
    let c = Progress.discreteProgress(totalUnitCount: 10)
    p.resignCurrent()
    r.record("initial", c.totalUnitCount)
    c.totalUnitCount = 10
    c.completedUnitCount = 6
    r.record("parent", p.fractionCompleted)
}
