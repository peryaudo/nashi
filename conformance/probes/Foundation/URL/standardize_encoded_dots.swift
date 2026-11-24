// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_standardize_encoded_dots(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a/%2E%2E/b") else {
        r.record("parsed", false)
        return
    }
    var v = u
    v.standardize()
    r.record("absoluteString", v.absoluteString)
}
