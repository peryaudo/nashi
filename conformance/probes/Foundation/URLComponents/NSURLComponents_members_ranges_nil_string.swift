// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLComponents_members_ranges_nil_string(_ r: Recorder) {
    let o = NSURLComponents(string: "https://h/a")!
    o.path = "b"
    let p = o.rangeOfPath
    r.record("string", o.string)
    r.record("path", [p.location == NSNotFound, p.length])
    let e = NSURLComponents()
    r.record("emptyPath", [e.rangeOfPath.location == NSNotFound, e.rangeOfPath.length])
}
