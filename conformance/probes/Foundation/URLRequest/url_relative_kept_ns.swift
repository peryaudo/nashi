// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_url_relative_kept_ns(_ r: Recorder) {
    let base = URL(string: "https://example.com/dir/")!
    let rel = URL(string: "a/b?x=1", relativeTo: base)!
    let q = NSURLRequest(url: rel)
    r.record("relative", q.url?.relativeString)
    r.record("base", q.url?.baseURL?.absoluteString)
}
