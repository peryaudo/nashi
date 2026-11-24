// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_queryItems_set_special_characters(_ r: Recorder) {
    guard var c = URLComponents(string: "http://example.com/") else {
        r.record("parsed", false)
        return
    }
    c.queryItems = [URLQueryItem(name: "a&b=c", value: "d&e=f+g;h \u{E9}")]
    r.record("percentEncodedQuery", c.percentEncodedQuery)
    r.record("queryItems", c.queryItems?.map { [$0.name, $0.value] })
}
