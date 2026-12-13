// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_NSURLRequest_attribution(_ r: Recorder) {
    let k: KeyPath<NSURLRequest, NSURLRequest.Attribution> = \NSURLRequest.attribution
    _ = k
    r.record("compiled", true)
}
