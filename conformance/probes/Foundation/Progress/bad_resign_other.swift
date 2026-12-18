// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_bad_resign_other(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: 10)
    let c = Progress.discreteProgress(totalUnitCount: 10)
    p.becomeCurrent(withPendingUnitCount: 2)
    c.becomeCurrent(withPendingUnitCount: 1)
    r.record("inner", Progress.current() === c)
    c.resignCurrent()
    r.record("outer", Progress.current() === p)
    p.resignCurrent()
    r.record("after", Progress.current() == nil)
}
