// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_override_localizedDescription(_ r: Recorder) {
    r.record("locale", Locale.current.identifier)
    r.record("languages", Bundle.main.preferredLocalizations)
     let p = Progress.discreteProgress(totalUnitCount: 10)
     p.localizedDescription = "custom"
     p.completedUnitCount = 5
     r.record("overridden", [p.localizedDescription ?? "", p.localizedAdditionalDescription ?? ""])
     p.localizedDescription = ""
     r.record("empty", p.localizedDescription)
     p.localizedDescription = nil
     r.record("reset", p.localizedDescription)
}
