// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_plain_descriptions(_ r: Recorder) {
    var sequence = 0
    func record(_ key: String, _ value: Any?) {
        r.record(key + "_" + String(sequence), value)
        sequence += 1
    }

    record("locale", Locale.current.identifier)
    record("languages", Bundle.main.preferredLocalizations)
     for (done, total) in [(0,0),(0,10),(1,10),(3,10),(10,10),(1,1),(-1,10),(5,-1),(1,3),(2,3),(999,1000),(12,10),(1234567,12345678),(1,200),(1,1000),(995,1000)] as [(Int64, Int64)] {
         let p = Progress.discreteProgress(totalUnitCount: total)
         p.completedUnitCount = done
         record("text", [p.localizedDescription ?? "", p.localizedAdditionalDescription ?? ""])
     }
}
