// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_queryItems_set(_ r: Recorder) {
    guard var c = URLComponents(string: "http://example.com/") else {
        r.record("parsed", false)
        return
    }
    c.queryItems = [URLQueryItem(name: "a", value: "1"), URLQueryItem(name: "b", value: "2")]
    r.record("percentEncodedQuery", c.percentEncodedQuery)
    r.record("string", c.string)
}
