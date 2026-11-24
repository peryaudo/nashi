// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_init_encoding_false_non_ascii(_ r: Recorder) {
    r.record("isNil", URLComponents(string: "http://example.com/pf\u{E4}d", encodingInvalidCharacters: false) == nil)
}
