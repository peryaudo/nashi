// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_equatable_hex_digit_case(_ r: Recorder) {
    r.record("equal", URLComponents(string: "http://example.com/%e9") == URLComponents(string: "http://example.com/%E9"))
}
