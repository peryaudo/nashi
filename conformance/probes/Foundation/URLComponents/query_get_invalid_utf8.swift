// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_query_get_invalid_utf8(_ r: Recorder) {
    guard let c = URLComponents(string: "http://example.com/?%FF") else {
        r.record("parsed", false)
        return
    }
    r.record("query", c.query)
    r.record("percentEncodedQuery", c.percentEncodedQuery)
}
