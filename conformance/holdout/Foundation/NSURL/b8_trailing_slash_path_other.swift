// SPDX-License-Identifier: Apache-2.0
// B8: path from URL, from the bridged NSURL, and from the URL bridged back.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_b8_trailing_slash_path_other(_ r: Recorder) {
    guard let u = URL(string: "https://example.org/p/q/") else {
        r.record("unwrapped_u", false)
        return
    }
    let n = u as NSURL
    let back = n as URL
    r.record("url", u.path)
    r.record("nsurl", n.path)
    r.record("back", back.path)
}
