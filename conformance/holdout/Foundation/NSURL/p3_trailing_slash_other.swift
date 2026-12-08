// SPDX-License-Identifier: Apache-2.0
// P3: path from NSURL against URL.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_p3_trailing_slash_other(_ r: Recorder) {
    let text = "https://example.org/x/y/z/"
    guard let n = NSURL(string: text) else {
        r.record("unwrapped_n", false)
        return
    }
    guard let u = URL(string: text) else {
        r.record("unwrapped_u", false)
        return
    }
    r.record("nsurl_path", n.path)
    r.record("url_path", u.path)
    r.record("url_path_unencoded", u.path(percentEncoded: false))
}
