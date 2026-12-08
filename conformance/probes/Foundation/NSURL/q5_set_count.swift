// SPDX-License-Identifier: Apache-2.0
// Q5: the count of a Set<NSURL> of objects that are equal in text or not.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_q5_set_count(_ r: Recorder) {
    let set: Set<NSURL> = [NSURL(string: "http://example.com/a")!, NSURL(string: "http://example.com/a")!,
        NSURL(string: "http://Example.com/a")!, NSURL(string: "a", relativeTo: URL(string: "http://example.com/")!)!]
    r.record("count", set.count)
}
