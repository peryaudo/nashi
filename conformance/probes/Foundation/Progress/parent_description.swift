// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_parent_description(_ r: Recorder) {
    r.record("locale", Locale.current.identifier)
    r.record("languages", Bundle.main.preferredLocalizations)
     let p = Progress.discreteProgress(totalUnitCount: 100)
     let c = Progress(totalUnitCount: 10, parent: p, pendingUnitCount: 50)
     c.kind = .file
     c.fileTotalCount = 3
     c.throughput = 2000
     c.completedUnitCount = 5
     r.record("parent", [p.localizedDescription ?? "", p.localizedAdditionalDescription ?? ""])
     r.record("child", [c.localizedDescription ?? "", c.localizedAdditionalDescription ?? ""])
}
