// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_observed_budget_steps(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: 12)
    let c = Progress(totalUnitCount: 10, parent: p, pendingUnitCount: 6)
    var events: [String] = []
    let token = p.observe(\.completedUnitCount, options: [.old, .new, .prior]) { _, change in
        events.append(String(describing: change.oldValue) + "|" + String(describing: change.newValue) + "|" + String(change.isPrior))
    }
    c.completedUnitCount = 6
    events.append("first return")
    c.completedUnitCount = 12
    events.append("second return")
    token.invalidate()
    r.record("events", events)
}
