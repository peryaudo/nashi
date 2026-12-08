// SPDX-License-Identifier: Apache-2.0
// A7: standardized of a relative URL with a base.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_a7_relative_with_base(_ r: Recorder) {
    func optURL(_ u: URL?, _ p: String) {
        r.record(p + "isNil", u == nil)
        r.record(p + "relativeString", u?.relativeString)
        r.record(p + "absoluteString", u?.absoluteString)
        r.record(p + "baseURL_isNil", u.map { $0.baseURL == nil })
    }
    guard let base = URL(string: "http://example.com/a/b/") else {
        r.record("unwrapped_base", false)
        return
    }
    guard let n = NSURL(string: "../c", relativeTo: base) else {
        r.record("unwrapped_n", false)
        return
    }
    let std = n.standardized
    optURL(std, "nsurl_")
    r.record("nsurl_base_absoluteString", std?.baseURL?.absoluteString)
    let u = URL(string: "../c", relativeTo: base)!.standardized
    r.record("url_relativeString", u.relativeString)
    r.record("url_absoluteString", u.absoluteString)
}
