// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_bad_resign_empty(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: 10)
    r.record("before", Progress.current() == nil)
    p.becomeCurrent(withPendingUnitCount: 1)
    r.record("current", Progress.current() === p)
    p.resignCurrent()
    r.record("after", Progress.current() == nil)
}
