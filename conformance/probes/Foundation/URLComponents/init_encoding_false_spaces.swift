// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_init_encoding_false_spaces(_ r: Recorder) {
    r.record("isNil", URLComponents(string: "http://example.com/a b?c d#e f", encodingInvalidCharacters: false) == nil)
}
