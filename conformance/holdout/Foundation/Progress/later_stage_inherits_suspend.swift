// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_later_stage_inherits_suspend(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: 12)
    p.pause()
    let c = Progress(totalUnitCount: 10, parent: p, pendingUnitCount: 7)
    
    r.record("child", [c.isCancelled, c.isPaused])
}
