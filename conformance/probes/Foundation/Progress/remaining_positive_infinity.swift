// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_remaining_positive_infinity(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: 100)
    p.completedUnitCount = 40
    p.kind = .file
    p.estimatedTimeRemaining = Double.infinity
    if let value = p.estimatedTimeRemaining {
        r.record("nan", value.isNaN)
        r.record("infinite", value.isInfinite)
        if !value.isNaN { r.record("negative", value.sign == .minus) }
    }
    r.record("present", p.estimatedTimeRemaining != nil)
    p.estimatedTimeRemaining = 100000
    r.record("reset", p.estimatedTimeRemaining)
    r.record("description", p.localizedAdditionalDescription)
    r.record("locale", Locale.current.identifier)
}
