// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_t6_trimming(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    r.record("spaces", ns("  ab  ").trimmingCharacters(in: .whitespaces))
    r.record("newline_whitespaces", ns("ab\n").trimmingCharacters(in: .whitespaces))
    r.record("newline_whitespacesAndNewlines", ns("ab\n").trimmingCharacters(in: .whitespacesAndNewlines))
    r.record("inside", ns(" a b ").trimmingCharacters(in: .whitespaces))
    r.record("all", ns("   ").trimmingCharacters(in: .whitespaces))
    r.record("empty_receiver", ns("").trimmingCharacters(in: .whitespaces))
    r.record("empty_set", ns(" ab ").trimmingCharacters(in: CharacterSet()))
    r.record("nothing", ns("ab").trimmingCharacters(in: .whitespaces))
}
