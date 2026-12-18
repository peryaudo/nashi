// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_child_state_propagation(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: 10)
    let c = Progress(totalUnitCount: 10, parent: p, pendingUnitCount: 4)
    let g = Progress(totalUnitCount: 5, parent: c, pendingUnitCount: 3)
    p.pause()
    r.record("paused", [p.isPaused, c.isPaused, g.isPaused])
    p.resume()
    r.record("resumed", [p.isPaused, c.isPaused, g.isPaused])
    c.cancel()
    r.record("childCancelled", [p.isCancelled, c.isCancelled, g.isCancelled])
    p.cancel()
    r.record("allCancelled", [p.isCancelled, c.isCancelled, g.isCancelled])
}
