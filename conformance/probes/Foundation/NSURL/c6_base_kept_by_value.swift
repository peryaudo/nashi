// SPDX-License-Identifier: Apache-2.0
// C6: the base read back equals the base given.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_c6_base_kept_by_value(_ r: Recorder) {
    guard let b = URL(string: "http://example.com/a/") else {
        r.record("unwrapped_b", false)
        return
    }
    guard let n = NSURL(string: "c", relativeTo: b) else {
        r.record("unwrapped_n", false)
        return
    }
    r.record("baseEqual", n.baseURL == b)
    r.record("base_absoluteString", n.baseURL?.absoluteString)
}
