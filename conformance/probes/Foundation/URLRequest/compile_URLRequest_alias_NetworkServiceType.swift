// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_URLRequest_alias_NetworkServiceType(_ r: Recorder) {
    let t: URLRequest.NetworkServiceType.Type = NSURLRequest.NetworkServiceType.self
    _ = t
    r.record("compiled", true)
}
