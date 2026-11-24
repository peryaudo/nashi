// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_append_queryItems_to_no_query(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a/b") else {
        r.record("parsed", false)
        return
    }
    var v = u
    v.append(queryItems: [URLQueryItem(name: "k", value: "v")])
    r.record("absoluteString", v.absoluteString)
}
