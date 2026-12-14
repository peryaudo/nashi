// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSessionConfiguration_waitsForConnectivity(_ r: Recorder) {
    func check(_ value: URLSessionConfiguration, _ input: Bool) {
        let _: Bool = value.waitsForConnectivity
        value.waitsForConnectivity = input
    }
    _ = check
    r.record("compiled", true)
}
