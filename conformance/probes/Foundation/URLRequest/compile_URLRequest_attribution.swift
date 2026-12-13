// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_URLRequest_attribution(_ r: Recorder) {
    let k: WritableKeyPath<URLRequest, NSURLRequest.Attribution> = \URLRequest.attribution
    _ = k
    r.record("compiled", true)
}
