// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_string_encoding_false_lone_percent(_ r: Recorder) {
    let u = URL(string: "http://example.com/100%", encodingInvalidCharacters: false)
    r.record("isNil", u == nil)
    r.record("absoluteString", u?.absoluteString)
}
