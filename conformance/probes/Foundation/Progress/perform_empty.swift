// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_perform_empty(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: 10)
    let result = p.performAsCurrent(withPendingUnitCount: 4) {
        r.record("inside", Progress.current() === p)
        return 42
    }
    r.record("result", result)
    r.record("after", Progress.current() == nil)
    r.record("completed", p.completedUnitCount)
    r.record("fraction", p.fractionCompleted)
}
