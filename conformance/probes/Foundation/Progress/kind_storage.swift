// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_kind_storage(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: 10)
    p.completedUnitCount = 2
    r.record("before", p.userInfo.keys.map { $0.rawValue }.sorted())
    p.kind = .file
    r.record("file", p.kind?.rawValue)
    r.record("after", p.userInfo.keys.map { $0.rawValue }.sorted())
    p.kind = ProgressKind("custom")
    r.record("custom", p.kind?.rawValue)
    r.record("text", p.localizedDescription)
}
