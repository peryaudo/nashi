// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSessionConfiguration_allowsUltraConstrainedNetworkAccess(_ r: Recorder) {
    func check(_ value: URLSessionConfiguration, _ input: Bool) {
        let _: Bool = value.allowsUltraConstrainedNetworkAccess
        value.allowsUltraConstrainedNetworkAccess = input
    }
    _ = check
    r.record("compiled", true)
}
