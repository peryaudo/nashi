// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_append_queryItems_to_mailto(_ r: Recorder) {
    guard let u = URL(string: "mailto:someone@example.com") else {
        r.record("parsed", false)
        return
    }
    var v = u
    v.append(queryItems: [URLQueryItem(name: "subject", value: "Hi there")])
    r.record("absoluteString", v.absoluteString)
}
