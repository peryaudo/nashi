// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_NSURLRequest_timeoutInterval(_ r: Recorder) {
    let k: KeyPath<NSURLRequest, TimeInterval> = \NSURLRequest.timeoutInterval
    _ = k
    r.record("compiled", true)
}
