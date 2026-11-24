// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_query_set_encodes(_ r: Recorder) {
    guard var c = URLComponents(string: "http://example.com/") else {
        r.record("parsed", false)
        return
    }
    c.query = "a=b c&d=\u{E9}#[]"
    r.record("query", c.query)
    r.record("percentEncodedQuery", c.percentEncodedQuery)
    r.record("string", c.string)
}
