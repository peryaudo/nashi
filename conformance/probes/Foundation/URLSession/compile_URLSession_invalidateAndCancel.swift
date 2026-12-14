// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSession_invalidateAndCancel(_ r: Recorder) {
    func check(_ value: URLSession) {
        value.invalidateAndCancel()
    }
    _ = check
    r.record("compiled", true)
}
