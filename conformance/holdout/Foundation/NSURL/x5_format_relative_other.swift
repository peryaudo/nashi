// SPDX-License-Identifier: Apache-2.0
// X5: NSURL as a CVarArg for %@.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_x5_format_relative_other(_ r: Recorder) {
    guard let n = NSURL(string: "q", relativeTo: URL(string: "https://example.org/p/")!) else {
        r.record("unwrapped_n", false)
        return
    }
    let formatted = String(format: "%@", n)
    r.record("formatted", formatted)
    r.record("isDescription", formatted == n.description)
}
