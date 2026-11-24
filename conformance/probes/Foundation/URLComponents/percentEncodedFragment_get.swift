// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_percentEncodedFragment_get(_ r: Recorder) {
    guard let c = URLComponents(string: "http://example.com/#a%20b") else {
        r.record("parsed", false)
        return
    }
    r.record("percentEncodedFragment", c.percentEncodedFragment)
}
