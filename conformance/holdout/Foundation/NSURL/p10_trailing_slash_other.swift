// SPDX-License-Identifier: Apache-2.0
// P10: the path-component properties from NSURL and from URL.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_p10_trailing_slash_other(_ r: Recorder) {
    let text = "https://example.org/x/y.z/"
    guard let n = NSURL(string: text) else {
        r.record("unwrapped_n", false)
        return
    }
    guard let u = URL(string: text) else {
        r.record("unwrapped_u", false)
        return
    }
    r.record("nsurl_lastPathComponent", n.lastPathComponent)
    r.record("nsurl_pathComponents", n.pathComponents)
    r.record("nsurl_pathExtension", n.pathExtension)
    r.record("url_lastPathComponent", u.lastPathComponent)
    r.record("url_pathComponents", u.pathComponents)
    r.record("url_pathExtension", u.pathExtension)
}
