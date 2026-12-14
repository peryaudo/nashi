// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_type_URLSessionTaskDelegate(_ r: Recorder) {
    let _: (any URLSessionTaskDelegate).Type = (any URLSessionTaskDelegate).self
    r.record("compiled", true)
}
