// SPDX-License-Identifier: Apache-2.0
// T1: description of an NSURL.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_t1_description_absolute(_ r: Recorder) {
    guard let n = NSURL(string: "http://example.com/a?b#c") else {
        r.record("unwrapped_n", false)
        return
    }
    r.record("description", n.description)
}
