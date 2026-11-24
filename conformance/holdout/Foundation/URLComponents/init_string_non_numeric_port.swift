// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_init_string_non_numeric_port(_ r: Recorder) {
    r.record("isNil", URLComponents(string: "http://example.com:abc/") == nil)
}
