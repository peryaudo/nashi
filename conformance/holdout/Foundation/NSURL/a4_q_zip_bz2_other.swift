// SPDX-License-Identifier: Apache-2.0
// A4: appendingPathExtension(_:) from NSURL and from URL.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_a4_q_zip_bz2_other(_ r: Recorder) {
    let text = "http://example.org/p/q"
    guard let n = NSURL(string: text) else {
        r.record("unwrapped_n", false)
        return
    }
    guard let u = URL(string: text) else {
        r.record("unwrapped_u", false)
        return
    }
    let fromClass = n.appendingPathExtension("zip.bz2")
    r.record("nsurl_isNil", fromClass == nil)
    r.record("nsurl_absoluteString", fromClass?.absoluteString)
    r.record("url_absoluteString", u.appendingPathExtension("zip.bz2").absoluteString)
}
