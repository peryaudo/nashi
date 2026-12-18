// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_extra_time_above_int64(_ r: Recorder) {
    r.record("locale", Locale.current.identifier)
    r.record("languages", Bundle.main.preferredLocalizations)
    let p = Progress.discreteProgress(totalUnitCount: 100)
    p.kind = .file
    p.completedUnitCount = 25
    p.estimatedTimeRemaining = Double(Int64.max).nextUp
    r.record("stored", p.estimatedTimeRemaining.map { String($0.bitPattern, radix: 16) })
    r.record("text", p.localizedAdditionalDescription)
}
