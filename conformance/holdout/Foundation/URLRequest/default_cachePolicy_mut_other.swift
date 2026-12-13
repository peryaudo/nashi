// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_default_cachePolicy_mut_other(_ r: Recorder) {
    let u = URL(string: "http://example.org/x/y?q=1")!
    let q = NSMutableURLRequest(url: u)
    r.record("raw", q.cachePolicy.rawValue)
    r.record("is_protocol_default", q.cachePolicy == .useProtocolCachePolicy)
}
