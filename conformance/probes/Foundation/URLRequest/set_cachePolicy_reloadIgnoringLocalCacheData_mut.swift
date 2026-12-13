// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_set_cachePolicy_reloadIgnoringLocalCacheData_mut(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let q = NSMutableURLRequest(url: u)
    q.cachePolicy = .reloadIgnoringLocalCacheData
    r.record("raw", q.cachePolicy.rawValue)
}
