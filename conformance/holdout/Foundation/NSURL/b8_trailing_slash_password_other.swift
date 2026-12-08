// SPDX-License-Identifier: Apache-2.0
// B8: password from URL, from the bridged NSURL, and from the URL bridged back.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_b8_trailing_slash_password_other(_ r: Recorder) {
    guard let u = URL(string: "ftp://ann:pa%20ss@example.org/x/") else {
        r.record("unwrapped_u", false)
        return
    }
    let n = u as NSURL
    let back = n as URL
    r.record("url", u.password)
    r.record("nsurl", n.password)
    r.record("back", back.password)
}
