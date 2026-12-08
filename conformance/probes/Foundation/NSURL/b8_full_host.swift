// SPDX-License-Identifier: Apache-2.0
// B8: host from URL, from the bridged NSURL, and from the URL bridged back.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_b8_full_host(_ r: Recorder) {
    guard let u = URL(string: "https://johnny:p4ssw0rd@www.example.com:443/script.ext;param=value?query=value#ref") else {
        r.record("unwrapped_u", false)
        return
    }
    let n = u as NSURL
    let back = n as URL
    r.record("url", u.host)
    r.record("nsurl", n.host)
    r.record("back", back.host)
}
