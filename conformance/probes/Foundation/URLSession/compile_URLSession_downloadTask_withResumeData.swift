// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSession_downloadTask_withResumeData(_ r: Recorder) {
    func check(_ value: URLSession, _ resumeData: Data) {
        let _: URLSessionDownloadTask = value.downloadTask(withResumeData: resumeData)
    }
    _ = check
    r.record("compiled", true)
}
