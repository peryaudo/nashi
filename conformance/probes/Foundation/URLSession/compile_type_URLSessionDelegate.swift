// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_type_URLSessionDelegate(_ r: Recorder) {
    let _: (any URLSessionDelegate).Type = (any URLSessionDelegate).self
    r.record("compiled", true)
}
