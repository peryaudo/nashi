// SPDX-License-Identifier: Apache-2.0
// B4: URL to NSURL and back.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_b4_url_round_trip_other(_ r: Recorder) {
    guard let u = URL(string: "https://example.org/p/q;r") else {
        r.record("unwrapped_u", false)
        return
    }
    let back = (u as NSURL) as URL
    r.record("equal", back == u)
    r.record("absoluteString", back.absoluteString)
}
