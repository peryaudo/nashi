// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_file_count_description_boundaries(_ r: Recorder) {
    r.record("locale", Locale.current.identifier)
    r.record("languages", Bundle.main.preferredLocalizations)
    let counts = [(0, 1), (1, 1), (0, 3), (1000, 1000), (1000, 12345), (12345, 123456)]
    for total: Int64 in [100, -1] {
        for (index, pair) in counts.enumerated() {
            let p = Progress.discreteProgress(totalUnitCount: total)
            p.kind = .file
            p.completedUnitCount = 25
            p.fileCompletedCount = pair.0
            p.fileTotalCount = pair.1
            r.record("text_" + String(total) + "_" + String(index), p.localizedAdditionalDescription)
        }
    }
}
