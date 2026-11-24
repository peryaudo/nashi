// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_percentEncodedQuery_set(_ r: Recorder) {
    guard var c = URLComponents(string: "http://example.com/") else {
        r.record("parsed", false)
        return
    }
    c.percentEncodedQuery = "a=%2B+&b=%20"
    r.record("percentEncodedQuery", c.percentEncodedQuery)
    r.record("query", c.query)
    r.record("queryItems", c.queryItems?.map { [$0.name, $0.value] })
}
