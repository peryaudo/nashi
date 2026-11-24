// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_fragment_method_true_lowercase_hex_kept(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/#%c3%a9") else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.fragment(percentEncoded: true))
}
