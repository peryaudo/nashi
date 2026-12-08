// SPDX-License-Identifier: Apache-2.0
// A4: appendingPathExtension(_:) with the bidirectional control U+2066 inside the extension.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_a4_b_bidi_2066(_ r: Recorder) {
    let text = "http://example.com/a/b"
    guard let n = NSURL(string: text) else {
        r.record("unwrapped_n", false)
        return
    }
    guard let u = URL(string: text) else {
        r.record("unwrapped_u", false)
        return
    }
    let ext = "t\u{2066}x"
    let fromClass = n.appendingPathExtension(ext)
    r.record("nsurl_isNil", fromClass == nil)
    r.record("nsurl_absoluteString", fromClass?.absoluteString)
    r.record("url_absoluteString", u.appendingPathExtension(ext).absoluteString)
}
