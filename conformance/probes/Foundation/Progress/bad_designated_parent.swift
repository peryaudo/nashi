// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_bad_designated_parent(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: 10)
    let c = Progress(totalUnitCount: 10, parent: p, pendingUnitCount: 2)
    _ = Progress(parent: p)
    r.record("returned", true)
}
