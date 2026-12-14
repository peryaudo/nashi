// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSession_init_configuration_delegate_delegateQueue(_ r: Recorder) {
    func check(_ configuration: URLSessionConfiguration, _ delegate: (any URLSessionDelegate)?, _ queue: OperationQueue?) {
        let _: URLSession = URLSession(configuration: configuration, delegate: delegate, delegateQueue: queue)
    }
    _ = check
    r.record("compiled", true)
}
