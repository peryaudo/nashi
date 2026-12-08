// SPDX-License-Identifier: Apache-2.0
// A5: deletingLastPathComponent from NSURL and from URL.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_a5_query_fragment(_ r: Recorder) {
    func optURL(_ u: URL?, _ p: String) {
        r.record(p + "isNil", u == nil)
        r.record(p + "relativeString", u?.relativeString)
        r.record(p + "absoluteString", u?.absoluteString)
        r.record(p + "baseURL_isNil", u.map { $0.baseURL == nil })
    }
    let text = "http://example.com/a/b?q#f"
    guard let n = NSURL(string: text) else {
        r.record("unwrapped_n", false)
        return
    }
    let fromClass = n.deletingLastPathComponent
    optURL(fromClass, "nsurl_")
    let u = URL(string: text)!.deletingLastPathComponent()
    r.record("url_relativeString", u.relativeString)
    r.record("url_absoluteString", u.absoluteString)
}
