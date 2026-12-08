// SPDX-License-Identifier: Apache-2.0
// A8: standardizingPath against URL.standardizedFileURL.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_a8_sp_absent_reductions_other(_ r: Recorder) {
    func optURL(_ u: URL?, _ p: String) {
        r.record(p + "isNil", u == nil)
        r.record(p + "relativeString", u?.relativeString)
        r.record(p + "absoluteString", u?.absoluteString)
        r.record(p + "baseURL_isNil", u.map { $0.baseURL == nil })
    }
    let text = "file:///nashi-probe-absent/p/.//q"
    guard let n = NSURL(string: text) else {
        r.record("unwrapped_n", false)
        return
    }
    optURL(n.standardizingPath, "nsurl_")
    r.record("url_absoluteString", URL(string: text)!.standardizedFileURL.absoluteString)
}
