// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_unstarted_scope_scenario(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: 12)
    let result = p.performAsCurrent(withPendingUnitCount: 7) {
        r.record("inside", Progress.current() === p)
        return 17
    }
    r.record("result", result)
    r.record("after", Progress.current() == nil)
    r.record("completed", p.completedUnitCount)
    r.record("fraction", p.fractionCompleted)
}
