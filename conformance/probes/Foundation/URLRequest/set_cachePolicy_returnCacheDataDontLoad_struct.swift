// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_set_cachePolicy_returnCacheDataDontLoad_struct(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    var q = URLRequest(url: u)
    q.cachePolicy = .returnCacheDataDontLoad
    r.record("raw", q.cachePolicy.rawValue)
}
