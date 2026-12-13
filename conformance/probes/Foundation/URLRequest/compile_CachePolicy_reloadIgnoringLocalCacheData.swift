// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_CachePolicy_reloadIgnoringLocalCacheData(_ r: Recorder) {
    let v: NSURLRequest.CachePolicy = .reloadIgnoringLocalCacheData
    _ = v
    r.record("compiled", true)
}
