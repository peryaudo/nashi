// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_append_queryItems_fragment_kept_after_query(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a#frag") else {
        r.record("parsed", false)
        return
    }
    var v = u
    v.append(queryItems: [URLQueryItem(name: "k", value: "v")])
    r.record("absoluteString", v.absoluteString)
}
