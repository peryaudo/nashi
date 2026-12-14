// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSession_delegate(_ r: Recorder) {
    func check(_ value: URLSession) { let _: (any URLSessionDelegate)? = value.delegate }
    _ = check
    r.record("compiled", true)
}
