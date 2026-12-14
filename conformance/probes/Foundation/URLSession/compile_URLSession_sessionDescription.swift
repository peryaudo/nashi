// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSession_sessionDescription(_ r: Recorder) {
    func check(_ value: URLSession, _ input: String?) {
        let _: String? = value.sessionDescription
        value.sessionDescription = input
    }
    _ = check
    r.record("compiled", true)
}
