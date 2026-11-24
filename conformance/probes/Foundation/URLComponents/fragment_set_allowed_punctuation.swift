// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_fragment_set_allowed_punctuation(_ r: Recorder) {
    guard var c = URLComponents(string: "http://example.com/") else {
        r.record("parsed", false)
        return
    }
    c.fragment = "-._~!$&'()*+,;=:@/?"
    r.record("percentEncodedFragment", c.percentEncodedFragment)
}
