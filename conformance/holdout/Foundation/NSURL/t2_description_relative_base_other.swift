// SPDX-License-Identifier: Apache-2.0
// T2: description of an NSURL.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_t2_description_relative_base_other(_ r: Recorder) {
    guard let n = NSURL(string: "q", relativeTo: URL(string: "https://example.org/p/")!) else {
        r.record("unwrapped_n", false)
        return
    }
    r.record("description", n.description)
}
