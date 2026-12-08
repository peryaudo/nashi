// SPDX-License-Identifier: Apache-2.0
// P9: host from NSURL against URL.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_p9_percent_encoded(_ r: Recorder) {
    func units(_ s: String?) -> [Int]? { s.map { $0.utf16.map { Int($0) } } }
    let text = "http://ex%61mple.com/"
    let n = NSURL(string: text)
    let u = URL(string: text)
    r.record("nsurl_isNil", n == nil)
    r.record("nsurl_host", n?.host)
    r.record("nsurl_host_utf16", units(n?.host))
    r.record("url_isNil", u == nil)
    r.record("url_host", u?.host)
    r.record("url_host_unencoded", u?.host(percentEncoded: false))
}
