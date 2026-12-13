// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_URLRequest_timeoutInterval(_ r: Recorder) {
    let k: WritableKeyPath<URLRequest, TimeInterval> = \URLRequest.timeoutInterval
    _ = k
    r.record("compiled", true)
}
