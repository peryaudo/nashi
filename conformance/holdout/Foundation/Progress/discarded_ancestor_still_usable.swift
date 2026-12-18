// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_discarded_ancestor_still_usable(_ r: Recorder) {
    var p: Progress? = Progress.discreteProgress(totalUnitCount: 12)
    let c = Progress(totalUnitCount: 10, parent: p!, pendingUnitCount: 7)
    weak var weakParent = p
    p = nil
    c.completedUnitCount = 6
    r.record("retained", weakParent != nil)
    r.record("fraction", c.fractionCompleted)
}
