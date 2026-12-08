// SPDX-License-Identifier: Apache-2.0
// T2: description of an NSURL.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_t2_description_nested_base(_ r: Recorder) {
    guard let n = NSURL(string: "d", relativeTo: URL(string: "c/", relativeTo: URL(string: "http://example.com/a/")!)!) else {
        r.record("unwrapped_n", false)
        return
    }
    r.record("description", n.description)
}
