// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_init_encoding_true_spaces(_ r: Recorder) {
    guard let c = URLComponents(string: "http://example.com/a b?c d#e f", encodingInvalidCharacters: true) else {
        r.record("parsed", false)
        return
    }
    r.record("string", c.string)
    r.record("path", c.path)
    r.record("query", c.query)
    r.record("fragment", c.fragment)
}
