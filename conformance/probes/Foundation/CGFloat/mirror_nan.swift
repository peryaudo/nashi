// SPDX-License-Identifier: Apache-2.0
// The mirror and dump of NaN.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_mirror_nan(_ r: Recorder) {
    let m = CGFloat.nan.customMirror
    var s = ""
    dump(CGFloat.nan, to: &s)
    r.record("count", m.children.count)
    r.record("subjectType", String(describing: m.subjectType))
    r.record("dump", s)
}
