// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSessionConfiguration_networkServiceType(_ r: Recorder) {
    func check(_ value: URLSessionConfiguration, _ input: NSURLRequest.NetworkServiceType) {
        let _: NSURLRequest.NetworkServiceType = value.networkServiceType
        value.networkServiceType = input
    }
    _ = check
    r.record("compiled", true)
}
