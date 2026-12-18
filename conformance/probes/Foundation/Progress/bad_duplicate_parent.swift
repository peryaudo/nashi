// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_bad_duplicate_parent(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: 10)
    let c = Progress(totalUnitCount: 10, parent: p, pendingUnitCount: 2)
    let q = Progress.discreteProgress(totalUnitCount: 10); q.addChild(c, withPendingUnitCount: 1)
    r.record("returned", true)
}
