// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_appending_queryItems_special_characters(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a/b") else {
        r.record("parsed", false)
        return
    }
    let v = u.appending(queryItems: [URLQueryItem(name: "a&b=c", value: "d e+f;g?h/i#j")])
    r.record("absoluteString", v.absoluteString)
}
