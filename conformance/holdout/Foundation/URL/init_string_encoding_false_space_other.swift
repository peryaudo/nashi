// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_string_encoding_false_space_other(_ r: Recorder) {
    let u = URL(string: "http://example.org/?q=one two", encodingInvalidCharacters: false)
    r.record("isNil", u == nil)
    r.record("absoluteString", u?.absoluteString)
}
