// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_appending_queryItems_existing_escape_in_value(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a/b") else {
        r.record("parsed", false)
        return
    }
    let v = u.appending(queryItems: [URLQueryItem(name: "p", value: "a%20b")])
    r.record("absoluteString", v.absoluteString)
}
