// SPDX-License-Identifier: Apache-2.0
// P12: baseURL of an absolute string given a base.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_p12_absolute_with_base(_ r: Recorder) {
    guard let base = URL(string: "http://other.example/a/") else {
        r.record("unwrapped_base", false)
        return
    }
    guard let n = NSURL(string: "http://example.com/x", relativeTo: base) else {
        r.record("unwrapped_n", false)
        return
    }
    r.record("baseURL_isNil", n.baseURL == nil)
    r.record("base_absoluteString", n.baseURL?.absoluteString)
}
