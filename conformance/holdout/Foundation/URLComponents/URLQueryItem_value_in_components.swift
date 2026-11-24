// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_URLQueryItem_value_in_components(_ r: Recorder) {
    var q = URLQueryItem(name: "a", value: "1")
    q.value = nil
    var c = URLComponents()
    c.queryItems = [q, URLQueryItem(name: "b", value: "2")]
    r.record("percentEncodedQuery", c.percentEncodedQuery)
}
