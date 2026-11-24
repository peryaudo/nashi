// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_string_curly_braces_in_path(_ r: Recorder) {
    let u = URL(string: "http://example.com/{id}")
    r.record("isNil", u == nil)
    r.record("absoluteString", u?.absoluteString)
}
