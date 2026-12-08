// SPDX-License-Identifier: Apache-2.0
// A6: deletingPathExtension from NSURL and from URL.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_a6_query_fragment(_ r: Recorder) {
    func optURL(_ u: URL?, _ p: String) {
        r.record(p + "isNil", u == nil)
        r.record(p + "relativeString", u?.relativeString)
        r.record(p + "absoluteString", u?.absoluteString)
        r.record(p + "baseURL_isNil", u.map { $0.baseURL == nil })
    }
    let text = "http://example.com/a/b.txt?q#f"
    guard let n = NSURL(string: text) else {
        r.record("unwrapped_n", false)
        return
    }
    optURL(n.deletingPathExtension, "nsurl_")
    r.record("url_absoluteString", URL(string: text)!.deletingPathExtension().absoluteString)
}
