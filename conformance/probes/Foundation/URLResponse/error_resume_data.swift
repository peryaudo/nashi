// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_error_resume_data(_ r: Recorder) {
    let data = Data([0, 1, 255])
    let inputs: [[String: Any]] = [
        [:], ["NSURLSessionDownloadTaskResumeData": data], ["NSURLSessionUploadTaskResumeData": data],
        ["NSURLSessionDownloadTaskResumeData": "wrong type", "NSURLSessionUploadTaskResumeData": "wrong type"],
    ]
    for (index, info) in inputs.enumerated() {
        let error = URLError(.networkConnectionLost, userInfo: info)
        r.record("case\(index)", [
            error.downloadTaskResumeData.map { Array($0) },
            error.uploadTaskResumeData.map { Array($0) },
        ])
    }
}
