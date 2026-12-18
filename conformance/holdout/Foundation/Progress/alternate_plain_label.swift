// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_alternate_plain_label(_ r: Recorder) {
    r.record("locale", Locale.current.identifier)
    r.record("languages", Bundle.main.preferredLocalizations)
     let p = Progress.discreteProgress(totalUnitCount: 12)
     p.localizedDescription = "alternate"
     p.completedUnitCount = 6
     r.record("overridden", [p.localizedDescription ?? "", p.localizedAdditionalDescription ?? ""])
     p.localizedDescription = ""
     r.record("empty", p.localizedDescription)
     p.localizedDescription = nil
     r.record("reset", p.localizedDescription)
}
