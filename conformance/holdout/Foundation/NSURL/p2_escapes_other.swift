// SPDX-License-Identifier: Apache-2.0
// P2: which parts remove percent-encoding.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_p2_escapes_other(_ r: Recorder) {
    func units(_ s: String?) -> [Int]? { s.map { $0.utf16.map { Int($0) } } }
    func parts(_ n: NSURL, _ p: String) {
        let absolute: String? = n.absoluteString
        r.record(p + "scheme", n.scheme)
        r.record(p + "user", n.user)
        r.record(p + "password", n.password)
        r.record(p + "host", n.host)
        r.record(p + "port", n.port?.intValue)
        r.record(p + "path", n.path)
        r.record(p + "query", n.query)
        r.record(p + "fragment", n.fragment)
        r.record(p + "relativePath", n.relativePath)
        r.record(p + "absoluteString", absolute)
        r.record(p + "lastPathComponent", n.lastPathComponent)
        r.record(p + "pathExtension", n.pathExtension)
        r.record(p + "pathComponents", n.pathComponents)
        r.record(p + "resourceSpecifier", n.resourceSpecifier)
    }
    let n = NSURL(string: "http://%61dmin:s%65cret@ex%61mple.org/%7Ex/f%69le.m%64?k%3Dv#s%65c")
    r.record("isNil", n == nil)
    if let n {
        parts(n, "")
        r.record("user_utf16", units(n.user))
        r.record("host_utf16", units(n.host))
        r.record("path_utf16", units(n.path))
        r.record("lastPathComponent_utf16", units(n.lastPathComponent))
    }
}
