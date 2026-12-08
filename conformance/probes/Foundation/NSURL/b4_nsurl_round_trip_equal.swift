// SPDX-License-Identifier: Apache-2.0
// B4: NSURL to URL and back, isEqual to the start.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_b4_nsurl_round_trip_equal(_ r: Recorder) {
    guard let n = NSURL(string: "c", relativeTo: URL(string: "http://example.com/a/")!) else {
        r.record("unwrapped_n", false)
        return
    }
    let back = (n as URL) as NSURL
    r.record("isEqual", back.isEqual(n))
    r.record("relativeString", back.relativeString)
}
