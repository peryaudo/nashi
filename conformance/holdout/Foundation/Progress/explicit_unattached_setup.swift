// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_explicit_unattached_setup(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: 30)
    p.becomeCurrent(withPendingUnitCount: 9)
    let c = Progress(parent: nil)
    p.resignCurrent()
    r.record("initial", c.totalUnitCount)
    c.totalUnitCount = 10
    c.completedUnitCount = 6
    r.record("parent", p.fractionCompleted)
}
