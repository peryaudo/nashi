// SPDX-License-Identifier: Apache-2.0
// C1: NSURL(string:) of the empty string.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_c1_empty_string(_ r: Recorder) {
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
    let n = NSURL(string: "")
    r.record("isNil", n == nil)
    if let n {
        readings(n, "")
        let second = NSURL(string: "")
        r.record("isEqualToSecond", second.map { n.isEqual($0) })
    }
}
