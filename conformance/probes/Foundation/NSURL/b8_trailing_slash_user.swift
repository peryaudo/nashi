// SPDX-License-Identifier: Apache-2.0
// B8: user from URL, from the bridged NSURL, and from the URL bridged back.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_b8_trailing_slash_user(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a/b/") else {
        r.record("unwrapped_u", false)
        return
    }
    let n = u as NSURL
    let back = n as URL
    r.record("url", u.user)
    r.record("nsurl", n.user)
    r.record("back", back.user)
}
