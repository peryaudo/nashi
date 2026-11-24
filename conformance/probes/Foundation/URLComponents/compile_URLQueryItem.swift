// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_compile_URLQueryItem(_ r: Recorder) {
    let reference: URLQueryItem.Type = URLQueryItem.self
    _ = reference
    r.record("compiled", true)
}
