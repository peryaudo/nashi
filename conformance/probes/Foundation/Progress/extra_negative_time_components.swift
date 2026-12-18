// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_extra_negative_time_components(_ r: Recorder) {
    r.record("locale", Locale.current.identifier)
    r.record("languages", Bundle.main.preferredLocalizations)
    let kinds: [ProgressKind?] = [nil, .file]
    for (index, kind) in kinds.enumerated() {
        for total: Int64 in [100, -1] {
            for seconds in [-61.0, -3661.0] {
                let p = Progress.discreteProgress(totalUnitCount: total)
                p.kind = kind
                p.completedUnitCount = 25
                p.estimatedTimeRemaining = seconds
                r.record("text_" + String(index) + "_" + String(total) + "_" + String(seconds), p.localizedAdditionalDescription)
            }
        }
    }
}
