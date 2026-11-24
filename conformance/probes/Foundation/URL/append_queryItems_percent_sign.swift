// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_append_queryItems_percent_sign(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a/b") else {
        r.record("parsed", false)
        return
    }
    var v = u
    v.append(queryItems: [URLQueryItem(name: "p", value: "100%")])
    r.record("absoluteString", v.absoluteString)
}
