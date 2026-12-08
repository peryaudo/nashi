// SPDX-License-Identifier: Apache-2.0
// B4: NSURL to URL and back, the same object or not.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_b4_nsurl_round_trip_identity(_ r: Recorder) {
    guard let n = NSURL(string: "http://example.com/a") else {
        r.record("unwrapped_n", false)
        return
    }
    let back = (n as URL) as NSURL
    r.record("same", back === n)
}
