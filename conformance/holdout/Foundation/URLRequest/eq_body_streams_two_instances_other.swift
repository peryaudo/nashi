// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_eq_body_streams_two_instances_other(_ r: Recorder) {
    let u = URL(string: "http://example.org/x/y?q=1")!
    let a = NSMutableURLRequest(url: u)
    let b = NSMutableURLRequest(url: u)
    a.httpBodyStream = InputStream(data: Data("ab".utf8))
    b.httpBodyStream = InputStream(data: Data("cdef".utf8))
    r.record("equal", a.isEqual(b))
    r.record("hashEqual", a.hash == b.hash)
}
