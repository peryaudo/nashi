// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_percentage_decimal_boundaries(_ r: Recorder) {
    r.record("locale", Locale.current.identifier)
    r.record("languages", Bundle.main.preferredLocalizations)
    for done: Int64 in [29, 57, 58] {
        let p = Progress.discreteProgress(totalUnitCount: 100)
        p.completedUnitCount = done
        r.record("fraction_" + String(done), String(p.fractionCompleted.bitPattern, radix: 16))
        r.record("text_" + String(done), p.localizedDescription)
    }
}
