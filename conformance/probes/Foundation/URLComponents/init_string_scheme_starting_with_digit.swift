// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_init_string_scheme_starting_with_digit(_ r: Recorder) {
    r.record("isNil", URLComponents(string: "1http://example.com") == nil)
    r.record("scheme", URLComponents(string: "1http://example.com")?.scheme)
    r.record("path", URLComponents(string: "1http://example.com")?.path)
}
