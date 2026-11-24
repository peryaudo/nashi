// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_init_string_space(_ r: Recorder) {
    r.record("isNil", URLComponents(string: "http://example.com/a b") == nil)
    r.record("string", URLComponents(string: "http://example.com/a b")?.string)
}
