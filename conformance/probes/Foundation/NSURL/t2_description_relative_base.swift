// SPDX-License-Identifier: Apache-2.0
// T2: description of an NSURL.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_t2_description_relative_base(_ r: Recorder) {
    guard let n = NSURL(string: "c?d", relativeTo: URL(string: "http://example.com/a/")!) else {
        r.record("unwrapped_n", false)
        return
    }
    r.record("description", n.description)
}
