// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_description_masked(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: 10)
    let c = Progress(totalUnitCount: 5, parent: p, pendingUnitCount: 4)
    c.completedUnitCount = 2
    r.record("description", p.description.replacingOccurrences(of: "0x[0-9a-fA-F]+", with: "<address>", options: .regularExpression))
}
