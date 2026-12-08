// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_string_encoding_true_password_escape_and_space(_ r: Recorder) {
    let u = URL(string: "http://u:p%20q r@example.com/", encodingInvalidCharacters: true)
    r.record("isNil", u == nil)
    r.record("absoluteString", u?.absoluteString)
}
