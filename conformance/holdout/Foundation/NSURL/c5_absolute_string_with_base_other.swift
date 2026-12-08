// SPDX-License-Identifier: Apache-2.0
// C5: an absolute string with a base.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_c5_absolute_string_with_base_other(_ r: Recorder) {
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
    guard let base = URL(string: "https://example.org/p/q") else {
        r.record("unwrapped_base", false)
        return
    }
    guard let n = NSURL(string: "ftp://files.example/r", relativeTo: base) else {
        r.record("unwrapped_n", false)
        return
    }
    readings(n, "")
    r.record("base_absoluteString", n.baseURL?.absoluteString)
}
