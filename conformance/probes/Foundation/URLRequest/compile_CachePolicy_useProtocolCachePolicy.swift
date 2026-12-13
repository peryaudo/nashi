// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_CachePolicy_useProtocolCachePolicy(_ r: Recorder) {
    let v: NSURLRequest.CachePolicy = .useProtocolCachePolicy
    _ = v
    r.record("compiled", true)
}
