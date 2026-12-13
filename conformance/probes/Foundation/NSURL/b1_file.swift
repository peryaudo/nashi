// SPDX-License-Identifier: Apache-2.0
// B1: URL to NSURL keeps the readings.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_b1_file(_ r: Recorder) {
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
    let u = URL(filePath: "/nashi/a b")
    let n = u as NSURL
    urlReadings(u, "url_")
    readings(n, "nsurl_")
    r.record("nsurl_base_relativeString", n.baseURL?.relativeString)
    r.record("nsurl_base_absoluteString", n.baseURL?.absoluteString)
    r.record("dataEqual", n.dataRepresentation == u.dataRepresentation)
    r.record("url_data", [UInt8](u.dataRepresentation).map { Int($0) })
    r.record("nsurl_data", [UInt8](n.dataRepresentation).map { Int($0) })
}
