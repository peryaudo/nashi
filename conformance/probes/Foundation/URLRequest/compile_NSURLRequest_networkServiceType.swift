// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_NSURLRequest_networkServiceType(_ r: Recorder) {
    let k: KeyPath<NSURLRequest, NSURLRequest.NetworkServiceType> = \NSURLRequest.networkServiceType
    _ = k
    r.record("compiled", true)
}
