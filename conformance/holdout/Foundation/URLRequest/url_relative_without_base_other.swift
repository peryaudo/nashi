// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_url_relative_without_base_other(_ r: Recorder) {
    let rel = URL(string: "c/d?q")!
    let q = NSMutableURLRequest(url: rel)
    r.record("absolute", q.url?.absoluteString)
    r.record("base_nil", q.url?.baseURL == nil)
}
