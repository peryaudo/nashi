// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_percentEncodedQueryItems_after_query_items(_ r: Recorder) {
    guard var c = URLComponents(string: "http://example.com/") else {
        r.record("parsed", false)
        return
    }
    c.queryItems = [URLQueryItem(name: "k k", value: "a&b")]
    r.record("items", c.percentEncodedQueryItems?.map { [$0.name, $0.value] })
}
