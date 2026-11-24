// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_URLQueryItem_name_in_components(_ r: Recorder) {
    var q = URLQueryItem(name: "a", value: "1")
    q.name = "k \u{E9}"
    var c = URLComponents()
    c.queryItems = [q]
    r.record("percentEncodedQuery", c.percentEncodedQuery)
}
