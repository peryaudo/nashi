// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_current_again_after_resign(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: 10)
    p.becomeCurrent(withPendingUnitCount: 1)
    r.record("firstCurrent", Progress.current() === p)
    p.resignCurrent()
    p.becomeCurrent(withPendingUnitCount: 2)
    r.record("secondCurrent", Progress.current() === p)
    p.resignCurrent()
    r.record("total", p.completedUnitCount)
}
