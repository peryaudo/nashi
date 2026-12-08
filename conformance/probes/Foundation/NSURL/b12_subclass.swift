// SPDX-License-Identifier: Apache-2.0
// B12: a subclass of NSURL through the bridge.
import Foundation
import ProbeKit

private final class ProbeURLSubclass: NSURL, @unchecked Sendable {}

func probe_Foundation_NSURL_b12_subclass(_ r: Recorder) {
    func urlReadings(_ u: URL, _ p: String) {
        r.record(p + "relativeString", u.relativeString)
        r.record(p + "absoluteString", u.absoluteString)
        r.record(p + "baseURL_isNil", u.baseURL == nil)
        r.record(p + "scheme", u.scheme)
        r.record(p + "host", u.host)
        r.record(p + "path", u.path)
        r.record(p + "query", u.query)
        r.record(p + "fragment", u.fragment)
    }
    guard let s = ProbeURLSubclass(string: "c?d", relativeTo: URL(string: "http://example.com/a/")!) else {
        r.record("unwrapped_s", false)
        return
    }
    let back = (s as URL) as NSURL
    r.record("same", back === s)
    r.record("isSubclass", back is ProbeURLSubclass)
    urlReadings(s as URL, "")
}
