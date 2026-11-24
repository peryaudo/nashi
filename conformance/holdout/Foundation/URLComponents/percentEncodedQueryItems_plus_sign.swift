// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_percentEncodedQueryItems_plus_sign(_ r: Recorder) {
    guard var c = URLComponents(string: "http://example.com/") else {
        r.record("parsed", false)
        return
    }
    c.percentEncodedQueryItems = [URLQueryItem(name: "k", value: "a+b")]
    r.record("percentEncodedQuery", c.percentEncodedQuery)
    r.record("queryItems", c.queryItems?.map { [$0.name, $0.value] })
}
