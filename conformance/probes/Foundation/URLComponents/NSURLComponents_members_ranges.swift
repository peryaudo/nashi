// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit


func probe_Foundation_URLComponents_NSURLComponents_members_ranges(_ r: Recorder) {
    let o = NSURLComponents(string: "https://u:p@example.com:8080/a/b?x=1#frag")!
    let all: [(String, NSRange)] = [("scheme", o.rangeOfScheme), ("user", o.rangeOfUser), ("password", o.rangeOfPassword), ("host", o.rangeOfHost), ("port", o.rangeOfPort), ("path", o.rangeOfPath), ("query", o.rangeOfQuery), ("fragment", o.rangeOfFragment)]
    for (k, v) in all { r.record(k, [v.location == NSNotFound ? -1 : v.location, v.length]) }
    let e = NSURLComponents()
    r.record("emptyHost", [e.rangeOfHost.location == NSNotFound ? -1 : e.rangeOfHost.location, e.rangeOfHost.length])
}
