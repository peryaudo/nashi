// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_string_percent_lowercase_hex_kept(_ r: Recorder) {
    let u = URL(string: "http://example.com/%e9%c3")
    r.record("isNil", u == nil)
    r.record("absoluteString", u?.absoluteString)
}
