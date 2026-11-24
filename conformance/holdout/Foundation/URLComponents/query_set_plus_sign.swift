// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_query_set_plus_sign(_ r: Recorder) {
    guard var c = URLComponents(string: "http://example.com/") else {
        r.record("parsed", false)
        return
    }
    c.query = "a+b c"
    r.record("percentEncodedQuery", c.percentEncodedQuery)
}
