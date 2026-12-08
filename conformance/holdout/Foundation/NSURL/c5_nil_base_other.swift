// SPDX-License-Identifier: Apache-2.0
// C5: a relative string with a nil base.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_c5_nil_base_other(_ r: Recorder) {
    func readings(_ n: NSURL, _ p: String) {
        let absolute: String? = n.absoluteString
        r.record(p + "relativeString", n.relativeString)
        r.record(p + "absoluteString", absolute)
        r.record(p + "baseURL_isNil", n.baseURL == nil)
        r.record(p + "scheme", n.scheme)
        r.record(p + "host", n.host)
        r.record(p + "path", n.path)
        r.record(p + "query", n.query)
        r.record(p + "fragment", n.fragment)
    }
    guard let n = NSURL(string: "x/y/z?k", relativeTo: nil) else {
        r.record("unwrapped_n", false)
        return
    }
    readings(n, "")
}
