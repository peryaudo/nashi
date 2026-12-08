// SPDX-License-Identifier: Apache-2.0
// A2: appendingPathComponent on a relative URL with a base.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_a2_relative_with_base(_ r: Recorder) {
    func optURL(_ u: URL?, _ p: String) {
        r.record(p + "isNil", u == nil)
        r.record(p + "relativeString", u?.relativeString)
        r.record(p + "absoluteString", u?.absoluteString)
        r.record(p + "baseURL_isNil", u.map { $0.baseURL == nil })
    }
    guard let base = URL(string: "http://example.com/a/") else {
        r.record("unwrapped_base", false)
        return
    }
    guard let n = NSURL(string: "b/", relativeTo: base) else {
        r.record("unwrapped_n", false)
        return
    }
    let u = n.appendingPathComponent("c", isDirectory: false)
    optURL(u, "")
    r.record("base_absoluteString", u?.baseURL?.absoluteString)
}
