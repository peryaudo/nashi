// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_string_agrees_with_URLComponents_on_space(_ r: Recorder) {
    let s = "http://example.com/a b"
    r.record("urlIsNil", URL(string: s) == nil)
    r.record("componentsIsNil", URLComponents(string: s) == nil)
    r.record("strictURLIsNil", URL(string: s, encodingInvalidCharacters: false) == nil)
}
