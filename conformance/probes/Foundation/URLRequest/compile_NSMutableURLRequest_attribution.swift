// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_NSMutableURLRequest_attribution(_ r: Recorder) {
    let k: ReferenceWritableKeyPath<NSMutableURLRequest, NSURLRequest.Attribution> = \NSMutableURLRequest.attribution
    _ = k
    r.record("compiled", true)
}
