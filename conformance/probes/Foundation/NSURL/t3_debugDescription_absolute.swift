// SPDX-License-Identifier: Apache-2.0
// T3: debugDescription of an NSURL.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_t3_debugDescription_absolute(_ r: Recorder) {
    guard let n = NSURL(string: "http://example.com/a?b#c") else {
        r.record("unwrapped_n", false)
        return
    }
    r.record("debugDescription", n.debugDescription)
    r.record("sameAsDescription", n.debugDescription == n.description)
}
