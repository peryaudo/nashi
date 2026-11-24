// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_append_queryItems_special_characters_other(_ r: Recorder) {
    guard let u = URL(string: "https://example.org/x") else {
        r.record("parsed", false)
        return
    }
    var v = u
    v.append(queryItems: [URLQueryItem(name: "n=m", value: "1&2 3+4")])
    r.record("absoluteString", v.absoluteString)
}
