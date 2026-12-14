// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSession_allTasks(_ r: Recorder) {
    func check(_ value: URLSession) async { let _: [URLSessionTask] = await value.allTasks }
    _ = check
    r.record("compiled", true)
}
