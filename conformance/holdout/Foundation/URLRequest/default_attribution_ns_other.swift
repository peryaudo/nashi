// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_default_attribution_ns_other(_ r: Recorder) {
    let u = URL(string: "http://example.org/x/y?q=1")!
    let q = NSURLRequest(url: u)
    r.record("raw", q.attribution.rawValue)
    r.record("is_developer", q.attribution == .developer)
}
