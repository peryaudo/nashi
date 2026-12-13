// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_NSMutableURLRequest_init_url_cachePolicy_timeoutInterval(_ r: Recorder) {
    let f: (URL, NSURLRequest.CachePolicy, TimeInterval) -> NSMutableURLRequest = { NSMutableURLRequest(url: $0, cachePolicy: $1, timeoutInterval: $2) }
    _ = f
    r.record("compiled", true)
}
