// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit


func probe_Foundation_URLComponents_NSURLComponents_members_query_items(_ r: Recorder) {
    let o = NSURLComponents()
    o.queryItems = [URLQueryItem(name: "a b", value: "c&d"), URLQueryItem(name: "e", value: nil)]
    r.record("query", o.query)
    r.record("percentEncodedQuery", o.percentEncodedQuery)
    r.record("count", o.queryItems?.count)
    r.record("percentCount", o.percentEncodedQueryItems?.count)
}
