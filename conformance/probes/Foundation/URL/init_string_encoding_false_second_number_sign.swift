// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_string_encoding_false_second_number_sign(_ r: Recorder) {
    let u = URL(string: "http://example.com/#a#b", encodingInvalidCharacters: false)
    r.record("isNil", u == nil)
    r.record("absoluteString", u?.absoluteString)
}
