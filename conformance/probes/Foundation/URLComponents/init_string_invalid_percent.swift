// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_init_string_invalid_percent(_ r: Recorder) {
    r.record("isNil", URLComponents(string: "http://example.com/%zz") == nil)
    r.record("percentEncodedPath", URLComponents(string: "http://example.com/%zz")?.percentEncodedPath)
}
