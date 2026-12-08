// SPDX-License-Identifier: Apache-2.0
// K4: NSURL as a Set element builds.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_k4_set_element_builds(_ r: Recorder) {
    guard let a = NSURL(string: "http://example.com/a") else {
        r.record("unwrapped_a", false)
        return
    }
    let set: Set<NSURL> = [a]
    r.record("count", set.count)
}
