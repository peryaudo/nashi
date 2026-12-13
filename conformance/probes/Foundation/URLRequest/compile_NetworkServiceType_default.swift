// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_NetworkServiceType_default(_ r: Recorder) {
    let v: NSURLRequest.NetworkServiceType = .default
    _ = v
    r.record("compiled", true)
}
