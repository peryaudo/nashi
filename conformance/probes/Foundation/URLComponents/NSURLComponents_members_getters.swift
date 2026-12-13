// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit


func probe_Foundation_URLComponents_NSURLComponents_members_getters(_ r: Recorder) {
    let o = NSURLComponents(string: "https://u:p@example.com:8080/a/b?x=1&y=2#frag")!
    r.record("string", o.string)
    r.record("scheme", o.scheme)
    r.record("user", o.user)
    r.record("password", o.password)
    r.record("host", o.host)
    r.record("port", o.port?.intValue)
    r.record("path", o.path)
    r.record("query", o.query)
    r.record("fragment", o.fragment)
    r.record("url", o.url?.absoluteString)
}
