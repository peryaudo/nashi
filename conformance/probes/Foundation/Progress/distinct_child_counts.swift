// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_distinct_child_counts(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: 10)
    let c = Progress(totalUnitCount: 10, parent: p, pendingUnitCount: 2)
    let other = Progress.discreteProgress(totalUnitCount: 10)
    func record(_ stage: String) {
        r.record(stage + "Counts", [p.completedUnitCount, c.completedUnitCount])
        r.record(stage + "Fractions", [p.fractionCompleted, c.fractionCompleted])
    }
    record("before")
    p.addChild(other, withPendingUnitCount: 1)
    record("attached")
    c.completedUnitCount = 1
    record("childAdvanced")
    p.completedUnitCount = 2
    record("parentAdvanced")
}
