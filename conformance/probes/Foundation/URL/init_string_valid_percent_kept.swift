// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_string_valid_percent_kept(_ r: Recorder) {
    let u = URL(string: "http://example.com/a%20b%2Fc")
    r.record("isNil", u == nil)
    r.record("absoluteString", u?.absoluteString)
}
