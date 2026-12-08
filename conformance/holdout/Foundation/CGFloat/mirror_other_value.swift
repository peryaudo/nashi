// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_mirror_other_value(_ r: Recorder) {
    let m = CGFloat(-0.25).customMirror
    var s = ""
    dump(CGFloat(-0.25), to: &s)
    r.record("count", m.children.count)
    r.record("displayStyle", m.displayStyle.map { String(describing: $0) })
    r.record("subjectType", String(describing: m.subjectType))
    r.record("dump", s)
}
