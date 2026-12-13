// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_URLRequest_cachePolicy(_ r: Recorder) {
    let k: WritableKeyPath<URLRequest, NSURLRequest.CachePolicy> = \URLRequest.cachePolicy
    _ = k
    r.record("compiled", true)
}
