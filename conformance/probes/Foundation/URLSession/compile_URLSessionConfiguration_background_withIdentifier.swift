// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSessionConfiguration_background_withIdentifier(_ r: Recorder) {
    func check(_ identifier: String) {
        let _: URLSessionConfiguration = URLSessionConfiguration.background(withIdentifier: identifier)
    }
    _ = check
    r.record("compiled", true)
}
