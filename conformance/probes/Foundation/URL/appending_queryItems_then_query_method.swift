// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_appending_queryItems_then_query_method(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a/b") else {
        r.record("parsed", false)
        return
    }
    let v = u.appending(queryItems: [URLQueryItem(name: "a b", value: "c&d")])
    r.record("encoded", v.query(percentEncoded: true))
    r.record("decoded", v.query(percentEncoded: false))
}
