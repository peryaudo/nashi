// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_url_relative_assign_mut(_ r: Recorder) {
    let base = URL(string: "https://example.com/dir/")!
    let rel = URL(string: "a/b?x=1", relativeTo: base)!
    let q = NSMutableURLRequest(url: URL(string: "https://other.example/")!)
    q.url = rel
    r.record("relative", q.url?.relativeString)
    r.record("absolute", q.url?.absoluteString)
    r.record("base", q.url?.baseURL?.absoluteString)
}
