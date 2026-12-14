// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_type_URLSessionDataTask(_ r: Recorder) {
    let _: URLSessionDataTask.Type = URLSessionDataTask.self
    r.record("compiled", true)
}
