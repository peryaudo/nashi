// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_string_encoding_true_user_space_path_escape(_ r: Recorder) {
    let u = URL(string: "http://u v@example.com/a%20b", encodingInvalidCharacters: true)
    r.record("isNil", u == nil)
    r.record("absoluteString", u?.absoluteString)
}
