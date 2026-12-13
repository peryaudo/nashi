// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_default_attribution_ns(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let q = NSURLRequest(url: u)
    r.record("raw", q.attribution.rawValue)
    r.record("is_developer", q.attribution == .developer)
}
