// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSessionConfiguration_protocolClasses(_ r: Recorder) {
    func check(_ value: URLSessionConfiguration, _ input: [AnyClass]?) {
        let _: [AnyClass]? = value.protocolClasses
        value.protocolClasses = input
    }
    _ = check
    r.record("compiled", true)
}
