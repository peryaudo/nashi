// SPDX-License-Identifier: Apache-2.0
// Q6: == and != on NSURL against isEqual(_:).
import Foundation
import ProbeKit

func probe_Foundation_NSURL_q6_two_splits(_ r: Recorder) {
    guard let a = NSURL(string: "b/c", relativeTo: URL(string: "http://example.com/a/")!) else {
        r.record("unwrapped_a", false)
        return
    }
    guard let b = NSURL(string: "c", relativeTo: URL(string: "http://example.com/a/b/")!) else {
        r.record("unwrapped_b", false)
        return
    }
    r.record("equalOperator", a == b)
    r.record("notEqualOperator", a != b)
    r.record("isEqual", a.isEqual(b))
}
