// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSession_finishTasksAndInvalidate(_ r: Recorder) {
    func check(_ value: URLSession) {
        value.finishTasksAndInvalidate()
    }
    _ = check
    r.record("compiled", true)
}
