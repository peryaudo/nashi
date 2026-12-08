// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_mirror_children_zero(_ r: Recorder) {
    let m = Mirror(reflecting: CGFloat(0))
    r.record("count", m.children.count)
    r.record("displayStyle", m.displayStyle.map { String(describing: $0) })
    r.record("subjectType", String(describing: m.subjectType))
}
