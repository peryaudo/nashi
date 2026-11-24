// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_init_encoding_true_lone_percent(_ r: Recorder) {
    r.record("isNil", URLComponents(string: "http://example.com/100%", encodingInvalidCharacters: true) == nil)
    r.record("percentEncodedPath", URLComponents(string: "http://example.com/100%", encodingInvalidCharacters: true)?.percentEncodedPath)
}
