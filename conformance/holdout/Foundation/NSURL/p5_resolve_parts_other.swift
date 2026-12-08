// SPDX-License-Identifier: Apache-2.0
// P5: whether the parts resolve against the base.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_p5_resolve_parts_other(_ r: Recorder) {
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
    guard let base = URL(string: "https://u2:p2@example.org:8443/m/n?o") else {
        r.record("unwrapped_base", false)
        return
    }
    guard let n = NSURL(string: "k?l#m", relativeTo: base) else {
        r.record("unwrapped_n", false)
        return
    }
    parts(n, "")
}
