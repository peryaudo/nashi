// SPDX-License-Identifier: Apache-2.0
// P8: whether two readings of port are the same object.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_p8_port_identity(_ r: Recorder) {
    guard let n = NSURL(string: "http://example.com:8080/") else {
        r.record("unwrapped_n", false)
        return
    }
    guard let a = n.port else {
        r.record("unwrapped_a", false)
        return
    }
    guard let b = n.port else {
        r.record("unwrapped_b", false)
        return
    }
    r.record("same", a === b)
    r.record("equal", a.isEqual(b))
}
