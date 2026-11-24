// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_percentEncodedFragment_set_nil(_ r: Recorder) {
    guard var c = URLComponents(string: "http://example.com/#f") else {
        r.record("parsed", false)
        return
    }
    c.percentEncodedFragment = nil
    r.record("fragment", c.fragment)
    r.record("string", c.string)
}
