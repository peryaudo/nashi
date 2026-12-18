// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_bad_current_twice(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: 10)
    let c = Progress(totalUnitCount: 10, parent: p, pendingUnitCount: 2)
    p.becomeCurrent(withPendingUnitCount: 1); p.becomeCurrent(withPendingUnitCount: 1); p.resignCurrent(); p.resignCurrent()
    r.record("returned", true)
}
