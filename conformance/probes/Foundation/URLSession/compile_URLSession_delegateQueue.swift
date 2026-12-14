// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSession_delegateQueue(_ r: Recorder) {
    func check(_ value: URLSession) { let _: OperationQueue = value.delegateQueue }
    _ = check
    r.record("compiled", true)
}
