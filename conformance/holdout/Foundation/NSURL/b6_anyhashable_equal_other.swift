// SPDX-License-Identifier: Apache-2.0
// B6: AnyHashable of NSURL against AnyHashable of URL.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_b6_anyhashable_equal_other(_ r: Recorder) {
    guard let u = URL(string: "https://example.org/p#f") else {
        r.record("unwrapped_u", false)
        return
    }
    guard let n = NSURL(string: "https://example.org/p#f") else {
        r.record("unwrapped_n", false)
        return
    }
    r.record("equal", AnyHashable(n) == AnyHashable(u))
}
