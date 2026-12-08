// SPDX-License-Identifier: Apache-2.0
// A2: appendingPathComponent on the object NSURL(string:) gives for the empty string, if any.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_a2_empty_object(_ r: Recorder) {
    func optURL(_ u: URL?, _ p: String) {
        r.record(p + "isNil", u == nil)
        r.record(p + "relativeString", u?.relativeString)
        r.record(p + "absoluteString", u?.absoluteString)
        r.record(p + "baseURL_isNil", u.map { $0.baseURL == nil })
    }
    let n = NSURL(string: "")
    r.record("receiver_isNil", n == nil)
    if let n {
        optURL(n.appendingPathComponent("c", isDirectory: false), "")
    }
}
