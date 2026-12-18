// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_override_localizedAdditionalDescription(_ r: Recorder) {
    r.record("locale", Locale.current.identifier)
    r.record("languages", Bundle.main.preferredLocalizations)
     let p = Progress.discreteProgress(totalUnitCount: 10)
     p.localizedAdditionalDescription = "custom"
     p.completedUnitCount = 5
     r.record("overridden", [p.localizedDescription ?? "", p.localizedAdditionalDescription ?? ""])
     p.localizedAdditionalDescription = ""
     r.record("empty", p.localizedAdditionalDescription)
     p.localizedAdditionalDescription = nil
     r.record("reset", p.localizedAdditionalDescription)
}
