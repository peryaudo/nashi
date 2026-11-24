// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_string_scheme_with_underscore(_ r: Recorder) {
    let u = URL(string: "my_app://example.com/")
    r.record("isNil", u == nil)
    r.record("absoluteString", u?.absoluteString)
}
