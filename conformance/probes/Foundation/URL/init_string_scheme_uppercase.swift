// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_string_scheme_uppercase(_ r: Recorder) {
    let u = URL(string: "HTTP://EXAMPLE.com/A")
    r.record("isNil", u == nil)
    r.record("absoluteString", u?.absoluteString)
}
