// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_Attribution_developer(_ r: Recorder) {
    let v: NSURLRequest.Attribution = .developer
    _ = v
    r.record("compiled", true)
}
