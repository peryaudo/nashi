// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_released_done_stage(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: 12)
    var c: Progress? = Progress(totalUnitCount: 10, parent: p, pendingUnitCount: 7)
    weak var weakChild = c
    c?.completedUnitCount = 2
    c?.completedUnitCount = 12
    c = nil
    r.record("retained", weakChild != nil)
    r.record("fraction", p.fractionCompleted)
    r.record("completed", p.completedUnitCount)
}
