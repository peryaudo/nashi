// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_fragment_set_empty(_ r: Recorder) {
    guard var c = URLComponents(string: "http://example.com/") else {
        r.record("parsed", false)
        return
    }
    c.fragment = ""
    r.record("fragment", c.fragment)
    r.record("string", c.string)
}
