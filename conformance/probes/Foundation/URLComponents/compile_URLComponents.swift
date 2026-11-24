// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_compile_URLComponents(_ r: Recorder) {
    let reference: URLComponents.Type = URLComponents.self
    _ = reference
    r.record("compiled", true)
}
