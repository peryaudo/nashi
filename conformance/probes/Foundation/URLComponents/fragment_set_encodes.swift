// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_fragment_set_encodes(_ r: Recorder) {
    guard var c = URLComponents(string: "http://example.com/") else {
        r.record("parsed", false)
        return
    }
    c.fragment = "a b#c/?d \u{E9}"
    r.record("fragment", c.fragment)
    r.record("percentEncodedFragment", c.percentEncodedFragment)
    r.record("string", c.string)
}
