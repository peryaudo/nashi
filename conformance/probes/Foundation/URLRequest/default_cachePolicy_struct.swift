// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_default_cachePolicy_struct(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let q = URLRequest(url: u)
    r.record("raw", q.cachePolicy.rawValue)
    r.record("is_protocol_default", q.cachePolicy == .useProtocolCachePolicy)
}
