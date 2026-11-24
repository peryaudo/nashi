// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_percentEncodedFragment_set(_ r: Recorder) {
    guard var c = URLComponents(string: "http://example.com/") else {
        r.record("parsed", false)
        return
    }
    c.percentEncodedFragment = "a%20b%23c"
    r.record("percentEncodedFragment", c.percentEncodedFragment)
    r.record("fragment", c.fragment)
    r.record("string", c.string)
}
