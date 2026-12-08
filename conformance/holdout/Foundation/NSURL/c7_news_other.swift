// SPDX-License-Identifier: Apache-2.0
// C7: a string with a scheme and nothing hierarchical.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_c7_news_other(_ r: Recorder) {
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
    guard let n = NSURL(string: "news:comp.lang.swift") else {
        r.record("unwrapped_n", false)
        return
    }
    parts(n, "")
    r.record("standardized_isNil", n.standardized == nil)
    r.record("standardized_absoluteString", n.standardized?.absoluteString)
}
