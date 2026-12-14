// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSessionConfiguration_httpAdditionalHeaders(_ r: Recorder) {
    func check(_ value: URLSessionConfiguration, _ input: [AnyHashable : Any]?) {
        let _: [AnyHashable : Any]? = value.httpAdditionalHeaders
        value.httpAdditionalHeaders = input
    }
    _ = check
    r.record("compiled", true)
}
