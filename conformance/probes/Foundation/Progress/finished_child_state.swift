// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_finished_child_state(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: 10)
    
    let c = Progress(totalUnitCount: 10, parent: p, pendingUnitCount: 4)
    c.completedUnitCount = 10; p.pause(); p.cancel()
    r.record("child", [c.isCancelled, c.isPaused])
}
