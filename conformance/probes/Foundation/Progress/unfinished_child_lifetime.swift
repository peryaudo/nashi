// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_unfinished_child_lifetime(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: 10)
    var c: Progress? = Progress(totalUnitCount: 10, parent: p, pendingUnitCount: 4)
    weak var weakChild = c
    c?.completedUnitCount = 2
    
    c = nil
    r.record("retained", weakChild != nil)
    r.record("fraction", p.fractionCompleted)
    r.record("completed", p.completedUnitCount)
}
