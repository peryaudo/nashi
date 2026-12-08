// SPDX-License-Identifier: Apache-2.0
// A8: standardizingPath of a relative file URL with a base.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_a8_sp_relative_file_base(_ r: Recorder) {
    func optURL(_ u: URL?, _ p: String) {
        r.record(p + "isNil", u == nil)
        r.record(p + "relativeString", u?.relativeString)
        r.record(p + "absoluteString", u?.absoluteString)
        r.record(p + "baseURL_isNil", u.map { $0.baseURL == nil })
    }
    guard let base = URL(string: "file:///nashi-probe-absent/a/") else {
        r.record("unwrapped_base", false)
        return
    }
    guard let n = NSURL(string: "b/./c", relativeTo: base) else {
        r.record("unwrapped_n", false)
        return
    }
    optURL(n.standardizingPath, "nsurl_")
    r.record("url_absoluteString", URL(string: "b/./c", relativeTo: base)!.standardizedFileURL.absoluteString)
}
