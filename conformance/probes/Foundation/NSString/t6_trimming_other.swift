// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_t6_trimming_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    r.record("spaces", ns("\txy ").trimmingCharacters(in: .whitespaces))
    r.record("newline_whitespaces", ns("\nxy").trimmingCharacters(in: .whitespaces))
    r.record("newline_whitespacesAndNewlines", ns("\nxy").trimmingCharacters(in: .whitespacesAndNewlines))
    r.record("inside", ns("\tx\ty\t").trimmingCharacters(in: .whitespaces))
    r.record("all", ns("\t \t").trimmingCharacters(in: .whitespaces))
    r.record("empty_receiver", ns("").trimmingCharacters(in: .whitespaces))
    r.record("empty_set", ns("\txy\t").trimmingCharacters(in: CharacterSet()))
    r.record("nothing", ns("x y").trimmingCharacters(in: .whitespaces))
}
