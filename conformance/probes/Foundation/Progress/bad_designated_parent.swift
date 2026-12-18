// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_bad_designated_parent(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: 10)
    r.record("before", Progress.current() === p)
    p.becomeCurrent(withPendingUnitCount: 2)
    let c = Progress(parent: p)
    p.resignCurrent()
    c.totalUnitCount = 5
    c.completedUnitCount = 5
    r.record("parentCompleted", p.completedUnitCount)
}
