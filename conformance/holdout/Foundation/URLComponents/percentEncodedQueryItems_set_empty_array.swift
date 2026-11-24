// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_percentEncodedQueryItems_set_empty_array(_ r: Recorder) {
    guard var c = URLComponents(string: "http://example.com/") else {
        r.record("parsed", false)
        return
    }
    c.percentEncodedQueryItems = []
    r.record("query", c.query)
    r.record("string", c.string)
}
