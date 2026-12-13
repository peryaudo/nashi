// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_URLRequest_networkServiceType(_ r: Recorder) {
    let k: WritableKeyPath<URLRequest, NSURLRequest.NetworkServiceType> = \URLRequest.networkServiceType
    _ = k
    r.record("compiled", true)
}
