// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_string_encoding_false_curly_braces(_ r: Recorder) {
    let u = URL(string: "http://example.com/{id}", encodingInvalidCharacters: false)
    r.record("isNil", u == nil)
    r.record("absoluteString", u?.absoluteString)
}
