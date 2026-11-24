// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_percentEncodedQuery_after_query_items(_ r: Recorder) {
    var c = URLComponents()
    c.queryItems = [URLQueryItem(name: "k", value: "v w")]
    r.record("percentEncodedQuery", c.percentEncodedQuery)
}
