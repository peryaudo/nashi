// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_init_string_second_number_sign(_ r: Recorder) {
    r.record("isNil", URLComponents(string: "http://example.com/#a#b") == nil)
    r.record("percentEncodedFragment", URLComponents(string: "http://example.com/#a#b")?.percentEncodedFragment)
}
