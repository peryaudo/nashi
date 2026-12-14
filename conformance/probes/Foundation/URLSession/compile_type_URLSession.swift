// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_type_URLSession(_ r: Recorder) {
    let _: URLSession.Type = URLSession.self
    r.record("compiled", true)
}
