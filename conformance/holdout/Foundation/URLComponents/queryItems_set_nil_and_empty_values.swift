// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_queryItems_set_nil_and_empty_values(_ r: Recorder) {
    guard var c = URLComponents(string: "http://example.com/") else {
        r.record("parsed", false)
        return
    }
    c.queryItems = [URLQueryItem(name: "a", value: nil), URLQueryItem(name: "b", value: "")]
    r.record("percentEncodedQuery", c.percentEncodedQuery)
    r.record("queryItems", c.queryItems?.map { [$0.name, $0.value] })
}
