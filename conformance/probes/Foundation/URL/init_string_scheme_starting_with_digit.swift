// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_string_scheme_starting_with_digit(_ r: Recorder) {
    let u = URL(string: "1http://example.com")
    r.record("isNil", u == nil)
    r.record("absoluteString", u?.absoluteString)
}
