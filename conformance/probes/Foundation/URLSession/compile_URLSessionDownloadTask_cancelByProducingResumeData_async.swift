// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSessionDownloadTask_cancelByProducingResumeData_async(_ r: Recorder) {
    func check(_ value: URLSessionDownloadTask) async {
        let _: Data? = await value.cancelByProducingResumeData()
    }
    _ = check
    r.record("compiled", true)
}
