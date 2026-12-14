// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSession_flush_completionHandler(_ r: Recorder) {
    func check(_ value: URLSession, _ completionHandler: @escaping @Sendable () -> Void) {
        value.flush(completionHandler: completionHandler)
    }
    _ = check
    r.record("compiled", true)
}
