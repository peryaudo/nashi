// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_string_encoding_true_existing_escape_and_space_other(_ r: Recorder) {
    let u = URL(string: "http://example.com/x%2Fy z%41", encodingInvalidCharacters: true)
    r.record("isNil", u == nil)
    r.record("absoluteString", u?.absoluteString)
}
