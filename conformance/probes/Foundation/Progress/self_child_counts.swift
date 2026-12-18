// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_self_child_counts(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: 10)
    let c = Progress(totalUnitCount: 10, parent: p, pendingUnitCount: 2)
    func record(_ stage: String) {
        r.record(stage + "Counts", [p.completedUnitCount, c.completedUnitCount])
        r.record(stage + "Fractions", [p.fractionCompleted, c.fractionCompleted])
    }
    record("before")
    p.addChild(p, withPendingUnitCount: 1)
    r.record("attachedCounts", [p.completedUnitCount, c.completedUnitCount])
    r.record("attachedTotals", [p.totalUnitCount, c.totalUnitCount])
}
