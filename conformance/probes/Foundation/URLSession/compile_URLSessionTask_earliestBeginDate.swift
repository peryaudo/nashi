// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSessionTask_earliestBeginDate(_ r: Recorder) {
    func check(_ value: URLSessionTask, _ input: Date?) {
        let _: Date? = value.earliestBeginDate
        value.earliestBeginDate = input
    }
    _ = check
    r.record("compiled", true)
}
