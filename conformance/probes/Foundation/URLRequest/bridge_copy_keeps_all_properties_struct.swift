// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_bridge_copy_keeps_all_properties_struct(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    var q = URLRequest(url: u, cachePolicy: .returnCacheDataElseLoad, timeoutInterval: 11)
    q.httpMethod = "PUT"
    q.cookiePartitionIdentifier = "p"
    q.attribution = .user
    let n = q as NSURLRequest
    r.record("method", n.httpMethod)
    r.record("partition", n.cookiePartitionIdentifier)
    r.record("attribution", n.attribution.rawValue)
    r.record("policy", n.cachePolicy.rawValue)
}
