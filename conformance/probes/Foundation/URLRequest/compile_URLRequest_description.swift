// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_URLRequest_description(_ r: Recorder) {
    let f: (URLRequest) -> String = { $0.description }
    _ = f
    r.record("compiled", true)
}
