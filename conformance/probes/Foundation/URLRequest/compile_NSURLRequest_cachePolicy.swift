// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_NSURLRequest_cachePolicy(_ r: Recorder) {
    let k: KeyPath<NSURLRequest, NSURLRequest.CachePolicy> = \NSURLRequest.cachePolicy
    _ = k
    r.record("compiled", true)
}
