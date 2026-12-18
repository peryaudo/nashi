// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_ancestor_text_inputs(_ r: Recorder) {
    r.record("locale", Locale.current.identifier)
    r.record("languages", Bundle.main.preferredLocalizations)
     let p = Progress.discreteProgress(totalUnitCount: 120)
     let c = Progress(totalUnitCount: 10, parent: p, pendingUnitCount: 60)
     c.kind = .file
     c.fileTotalCount = 4
     c.throughput = 3000
     c.completedUnitCount = 6
     r.record("parent", [p.localizedDescription ?? "", p.localizedAdditionalDescription ?? ""])
     r.record("child", [c.localizedDescription ?? "", c.localizedAdditionalDescription ?? ""])
}
