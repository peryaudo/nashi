// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_type_URLSessionConfiguration(_ r: Recorder) {
    let _: URLSessionConfiguration.Type = URLSessionConfiguration.self
    r.record("compiled", true)
}
