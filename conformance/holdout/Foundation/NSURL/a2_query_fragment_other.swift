// SPDX-License-Identifier: Apache-2.0
// A2: appendingPathComponent on one kind of receiver.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_a2_query_fragment_other(_ r: Recorder) {
    func optURL(_ u: URL?, _ p: String) {
        r.record(p + "isNil", u == nil)
        r.record(p + "relativeString", u?.relativeString)
        r.record(p + "absoluteString", u?.absoluteString)
        r.record(p + "baseURL_isNil", u.map { $0.baseURL == nil })
    }
    guard let n = NSURL(string: "https://example.org/p/?k=v#s") else {
        r.record("unwrapped_n", false)
        return
    }
    optURL(n.appendingPathComponent("c", isDirectory: false), "")
}
