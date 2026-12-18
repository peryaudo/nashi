// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_current_nested(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: 10)
    let q = Progress.discreteProgress(totalUnitCount: 20)
    r.record("before", Progress.current() == nil)
    p.becomeCurrent(withPendingUnitCount: 3)
    r.record("outer", Progress.current() === p)
    q.becomeCurrent(withPendingUnitCount: 5)
    r.record("inner", Progress.current() === q)
    q.resignCurrent()
    r.record("restored", Progress.current() === p)
    p.resignCurrent()
    r.record("after", Progress.current() == nil)
    r.record("counts", [p.completedUnitCount, q.completedUnitCount])
}
