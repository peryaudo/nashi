// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_url_relative_without_base(_ r: Recorder) {
    let rel = URL(string: "a/b")!
    let q = URLRequest(url: rel)
    r.record("absolute", q.url?.absoluteString)
    r.record("base_nil", q.url?.baseURL == nil)
}
