// SPDX-License-Identifier: Apache-2.0
// E1: init(absoluteURLWithDataRepresentation:relativeTo:) of a relative reference.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_e1_absolute_init_relative_with_base_other(_ r: Recorder) {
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
    let n = NSURL(absoluteURLWithDataRepresentation: Data("../r?s".utf8), relativeTo: base)
    readings(n, "")
}
