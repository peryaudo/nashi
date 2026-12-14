// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_type_URLSessionTask(_ r: Recorder) {
    let _: URLSessionTask.Type = URLSessionTask.self
    r.record("compiled", true)
}
