// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_string_encoding_true_path_escape_fragment_space(_ r: Recorder) {
    let u = URL(string: "http://example.com/a%20b#c d", encodingInvalidCharacters: true)
    r.record("isNil", u == nil)
    r.record("absoluteString", u?.absoluteString)
}
