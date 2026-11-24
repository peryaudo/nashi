// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_debugDescription_encoded_text(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a%20b") else {
        r.record("parsed", false)
        return
    }
    r.record("debugDescription", u.debugDescription)
    r.record("reflecting", String(reflecting: u))
}
