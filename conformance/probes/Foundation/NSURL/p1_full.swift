// SPDX-License-Identifier: Apache-2.0
// P1: when each optional part is nil and when it is empty.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_p1_full(_ r: Recorder) {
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
    guard let n = NSURL(string: "https://johnny:p4ssw0rd@www.example.com:443/script.ext;param=value?query=value#ref") else {
        r.record("unwrapped_n", false)
        return
    }
    parts(n, "")
}
