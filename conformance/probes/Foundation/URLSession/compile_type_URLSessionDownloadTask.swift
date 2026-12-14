// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_type_URLSessionDownloadTask(_ r: Recorder) {
    let _: URLSessionDownloadTask.Type = URLSessionDownloadTask.self
    r.record("compiled", true)
}
