// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_init_string_non_ascii_path(_ r: Recorder) {
    r.record("isNil", URLComponents(string: "http://example.com/\u{E9}") == nil)
    r.record("percentEncodedPath", URLComponents(string: "http://example.com/\u{E9}")?.percentEncodedPath)
}
