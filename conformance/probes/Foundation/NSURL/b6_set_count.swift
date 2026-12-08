// SPDX-License-Identifier: Apache-2.0
// B6: a Set<AnyHashable> holding a URL and an equal NSURL.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_b6_set_count(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a") else {
        r.record("unwrapped_u", false)
        return
    }
    guard let n = NSURL(string: "http://example.com/a") else {
        r.record("unwrapped_n", false)
        return
    }
    let set: Set<AnyHashable> = [AnyHashable(u), AnyHashable(n)]
    r.record("count", set.count)
}
