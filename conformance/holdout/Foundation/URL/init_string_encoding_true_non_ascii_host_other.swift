// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_string_encoding_true_non_ascii_host_other(_ r: Recorder) {
    let u = URL(string: "http://\u{65E5}\u{672C}.example/", encodingInvalidCharacters: true)
    r.record("isNil", u == nil)
    r.record("absoluteString", u?.absoluteString)
}
