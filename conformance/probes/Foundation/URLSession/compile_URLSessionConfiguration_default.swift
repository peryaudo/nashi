// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSessionConfiguration_default(_ r: Recorder) {
    func check() { let _: URLSessionConfiguration = URLSessionConfiguration.default }
    _ = check
    r.record("compiled", true)
}
