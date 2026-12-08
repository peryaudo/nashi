// SPDX-License-Identifier: Apache-2.0
// A3: appendingPathComponent(_:) without the flag.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_a3_file_absent_other(_ r: Recorder) {
    func optURL(_ u: URL?, _ p: String) {
        r.record(p + "isNil", u == nil)
        r.record(p + "relativeString", u?.relativeString)
        r.record(p + "absoluteString", u?.absoluteString)
        r.record(p + "baseURL_isNil", u.map { $0.baseURL == nil })
    }
    guard let n = NSURL(string: "file:///") else {
        r.record("unwrapped_n", false)
        return
    }
    optURL(n.appendingPathComponent("nashi-probe-absent-other"), "")
}
