// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_append_queryItems_fragment_kept_after_query_other(_ r: Recorder) {
    guard let u = URL(string: "https://example.org/x?o=1#top") else {
        r.record("parsed", false)
        return
    }
    var v = u
    v.append(queryItems: [URLQueryItem(name: "k", value: "v")])
    r.record("absoluteString", v.absoluteString)
}
