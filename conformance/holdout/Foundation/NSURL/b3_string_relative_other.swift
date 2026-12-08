// SPDX-License-Identifier: Apache-2.0
// B3: NSURL to URL keeps the readings.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_b3_string_relative_other(_ r: Recorder) {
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
    guard let n = NSURL(string: "q#r", relativeTo: URL(string: "https://example.org/p/")!) else {
        r.record("unwrapped_n", false)
        return
    }
    let u = n as URL
    readings(n, "nsurl_")
    urlReadings(u, "url_")
}
