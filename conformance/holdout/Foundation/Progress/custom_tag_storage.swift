// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_custom_tag_storage(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: 12)
    p.completedUnitCount = 3
    r.record("before", p.userInfo.keys.map { $0.rawValue }.sorted())
    p.kind = .file
    r.record("file", p.kind?.rawValue)
    r.record("after", p.userInfo.keys.map { $0.rawValue }.sorted())
    p.kind = ProgressKind("other")
    r.record("other", p.kind?.rawValue)
    r.record("text", p.localizedDescription)
}
