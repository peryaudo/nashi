// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSessionConfiguration_ephemeral(_ r: Recorder) {
    func check() { let _: URLSessionConfiguration = URLSessionConfiguration.ephemeral }
    _ = check
    r.record("compiled", true)
}
