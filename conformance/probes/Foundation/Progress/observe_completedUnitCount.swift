// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_observe_completedUnitCount(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: 10)
    var log: [String] = []
    let token = p.observe(\.completedUnitCount, options: [.old, .new, .prior]) { _, change in
        log.append(String(describing: change.oldValue) + "|" + String(describing: change.newValue) + "|" + String(change.isPrior))
    }
    p.completedUnitCount = 5
    p.completedUnitCount = 10
    p.cancel()
    p.throughput = 2000
    token.invalidate()
    r.record("log", log)
}
