// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_string_scheme_with_plus_dot_minus(_ r: Recorder) {
    let u = URL(string: "a+b.c-d://example.com/")
    r.record("isNil", u == nil)
    r.record("absoluteString", u?.absoluteString)
}
