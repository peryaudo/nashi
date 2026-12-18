// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_extra_file_indeterminate_rates(_ r: Recorder) {
    r.record("locale", Locale.current.identifier)
    r.record("languages", Bundle.main.preferredLocalizations)
    for (index, rate) in [0, 1, 2000, 3300000, -1, -2000].enumerated() {
        let p = Progress.discreteProgress(totalUnitCount: -1)
        p.kind = .file
        p.throughput = rate
        r.record("rate" + String(index), rate)
        r.record("text" + String(index), p.localizedAdditionalDescription)
    }
}
