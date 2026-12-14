// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSessionConfiguration_httpMaximumConnectionsPerHost(_ r: Recorder) {
    func check(_ value: URLSessionConfiguration, _ input: Int) {
        let _: Int = value.httpMaximumConnectionsPerHost
        value.httpMaximumConnectionsPerHost = input
    }
    _ = check
    r.record("compiled", true)
}
