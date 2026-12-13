// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_type_URLRequest(_ r: Recorder) {
    let t: URLRequest.Type = URLRequest.self
    _ = t
    r.record("compiled", true)
}
