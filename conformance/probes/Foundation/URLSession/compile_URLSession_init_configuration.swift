// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSession_init_configuration(_ r: Recorder) {
    func check(_ configuration: URLSessionConfiguration) {
        let _: URLSession = URLSession(configuration: configuration)
    }
    _ = check
    r.record("compiled", true)
}
