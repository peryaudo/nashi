// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_string_encoding_true_path_space_fragment_escape(_ r: Recorder) {
    let u = URL(string: "http://example.com/a b#c%20d", encodingInvalidCharacters: true)
    r.record("isNil", u == nil)
    r.record("absoluteString", u?.absoluteString)
}
