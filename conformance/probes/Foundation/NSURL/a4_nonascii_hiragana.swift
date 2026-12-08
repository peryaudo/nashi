// SPDX-License-Identifier: Apache-2.0
// A4: the ordinary non-ASCII character U+3042 in the extension t<c>xt.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_a4_nonascii_hiragana(_ r: Recorder) {
    guard let n = NSURL(string: "http://example.com/a/b") else {
        r.record("unwrapped_n", false)
        return
    }
    guard let u = URL(string: "http://example.com/a/b") else {
        r.record("unwrapped_u", false)
        return
    }
    let ext = "t\u{3042}xt"
    let x = n.appendingPathExtension(ext)
    r.record("nsurl_isNil", x == nil)
    r.record("nsurl_absoluteString", x?.absoluteString)
    r.record("url_absoluteString", u.appendingPathExtension(ext).absoluteString)
}
