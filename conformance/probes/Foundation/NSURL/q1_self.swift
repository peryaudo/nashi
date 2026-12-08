// SPDX-License-Identifier: Apache-2.0
// Q1: isEqual(_:) of an object and itself.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_q1_self(_ r: Recorder) {
    guard let a = NSURL(string: "http://example.com/a?b#c") else {
        r.record("unwrapped_a", false)
        return
    }
    r.record("isEqual", a.isEqual(a))
}
