// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_percentEncodedQuery_set_empty(_ r: Recorder) {
    guard var c = URLComponents(string: "http://example.com") else {
        r.record("parsed", false)
        return
    }
    c.percentEncodedQuery = ""
    r.record("query", c.query)
    r.record("string", c.string)
}
