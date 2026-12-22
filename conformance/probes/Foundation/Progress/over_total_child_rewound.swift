// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_over_total_child_rewound(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: 20)
    p.completedUnitCount = 3
    let c = Progress(totalUnitCount: 4, parent: p, pendingUnitCount: 8)
    func read(_ key: String) {
        r.record(key + "Completed", p.completedUnitCount)
        r.record(key + "Fraction", p.fractionCompleted)
        r.record(key + "ChildFraction", c.fractionCompleted)
    }
    c.completedUnitCount = 10
    read("overTotal")
    c.completedUnitCount = 1
    read("rewound")
    c.completedUnitCount = 4
    read("refinished")
}
