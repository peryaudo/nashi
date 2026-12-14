// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSession_configuration(_ r: Recorder) {
    func check(_ value: URLSession) { let _: URLSessionConfiguration = value.configuration }
    _ = check
    r.record("compiled", true)
}
