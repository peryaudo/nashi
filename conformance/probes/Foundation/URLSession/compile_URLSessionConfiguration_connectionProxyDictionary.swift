// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSessionConfiguration_connectionProxyDictionary(_ r: Recorder) {
    func check(_ value: URLSessionConfiguration, _ input: [AnyHashable : Any]?) {
        let _: [AnyHashable : Any]? = value.connectionProxyDictionary
        value.connectionProxyDictionary = input
    }
    _ = check
    r.record("compiled", true)
}
