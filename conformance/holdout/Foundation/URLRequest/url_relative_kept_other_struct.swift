// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_url_relative_kept_other_struct(_ r: Recorder) {
    let base = URL(string: "http://example.org/x/y")!
    let rel = URL(string: "../z#f", relativeTo: base)!
    let q = URLRequest(url: rel)
    r.record("relative", q.url?.relativeString)
    r.record("absolute", q.url?.absoluteString)
}
