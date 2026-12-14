// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_type_URLSessionUploadTask(_ r: Recorder) {
    let _: URLSessionUploadTask.Type = URLSessionUploadTask.self
    r.record("compiled", true)
}
