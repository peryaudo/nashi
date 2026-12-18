// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_displayed_scenario_amounts(_ r: Recorder) {
    var sequence = 0
    func record(_ key: String, _ value: Any?) {
        r.record(key + "_" + String(sequence), value)
        sequence += 1
    }

    record("locale", Locale.current.identifier)
    record("languages", Bundle.main.preferredLocalizations)
     for (done, total) in [(2, 7), (4, 5), (101, 200), (12, 1000)] as [(Int64, Int64)] {
         let p = Progress.discreteProgress(totalUnitCount: total)
         p.completedUnitCount = done
         record("text", [p.localizedDescription ?? "", p.localizedAdditionalDescription ?? ""])
     }
}
