// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_string_encoding_false_plain_other(_ r: Recorder) {
    let u = URL(string: "ftp://example.org/x/y", encodingInvalidCharacters: false)
    r.record("isNil", u == nil)
    r.record("absoluteString", u?.absoluteString)
}
