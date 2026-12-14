// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSessionConfiguration_identifier(_ r: Recorder) {
    func check(_ value: URLSessionConfiguration) { let _: String? = value.identifier }
    _ = check
    r.record("compiled", true)
}
