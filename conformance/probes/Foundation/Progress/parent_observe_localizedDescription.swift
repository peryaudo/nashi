// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_parent_observe_localizedDescription(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: 10)
    let c = Progress(totalUnitCount: 10, parent: p, pendingUnitCount: 4)
    var events: [String] = []
    let token = p.observe(\.localizedDescription, options: [.old, .new, .prior]) { _, change in
        events.append(String(describing: change.oldValue) + "|" + String(describing: change.newValue) + "|" + String(change.isPrior))
    }
    c.completedUnitCount = 5
    events.append("first return")
    c.completedUnitCount = 10
    events.append("second return")
    token.invalidate()
    r.record("events", events)
}
