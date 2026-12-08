// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_string_digit_scheme_after_dot_slash(_ r: Recorder) {
    let u = URL(string: "./1http://example.com")
    r.record("isNil", u == nil)
    r.record("absoluteString", u?.absoluteString)
}
