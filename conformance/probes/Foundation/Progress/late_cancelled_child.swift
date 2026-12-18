// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_late_cancelled_child(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: 10)
    p.cancel()
    let c = Progress(totalUnitCount: 10, parent: p, pendingUnitCount: 4)
    
    r.record("child", [c.isCancelled, c.isPaused])
}
