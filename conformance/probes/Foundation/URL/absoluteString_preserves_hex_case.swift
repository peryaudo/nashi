// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_absoluteString_preserves_hex_case(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/%c3%A9") else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.absoluteString)
}
