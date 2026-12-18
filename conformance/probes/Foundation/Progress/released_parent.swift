// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_released_parent(_ r: Recorder) {
    var p: Progress? = Progress.discreteProgress(totalUnitCount: 10)
    let c = Progress(totalUnitCount: 10, parent: p!, pendingUnitCount: 4)
    weak var weakParent = p
    p = nil
    c.completedUnitCount = 5
    r.record("retained", weakParent != nil)
    r.record("fraction", c.fractionCompleted)
}
