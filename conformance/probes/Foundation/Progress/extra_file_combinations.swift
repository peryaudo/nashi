// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_extra_file_combinations(_ r: Recorder) {
    var sequence = 0
    func record(_ key: String, _ value: Any?) {
        r.record(key + "_" + String(sequence), value)
        sequence += 1
    }

    record("locale", Locale.current.identifier)
    record("languages", Bundle.main.preferredLocalizations)
     for total: Int64 in [100, -1] {
         for time: Double? in [nil, 61] {
             for rate: Int? in [nil, 2000] {
                 for files: Int? in [nil, 3] {
                     for done: Int? in [nil, 1] {
                         let p = Progress.discreteProgress(totalUnitCount: total)
                         p.kind = .file
                         p.completedUnitCount = 25
                         p.estimatedTimeRemaining = time
                         p.throughput = rate
                         p.fileTotalCount = files
                         p.fileCompletedCount = done
                         record("text", p.localizedAdditionalDescription)
                     }
                 }
             }
         }
     }
}
