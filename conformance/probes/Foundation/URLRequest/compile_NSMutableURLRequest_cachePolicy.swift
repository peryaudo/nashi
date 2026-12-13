// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_NSMutableURLRequest_cachePolicy(_ r: Recorder) {
    let k: ReferenceWritableKeyPath<NSMutableURLRequest, NSURLRequest.CachePolicy> = \NSMutableURLRequest.cachePolicy
    _ = k
    r.record("compiled", true)
}
