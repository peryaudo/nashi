// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_URLRequest_debugDescription(_ r: Recorder) {
    let f: (URLRequest) -> String = { $0.debugDescription }
    _ = f
    r.record("compiled", true)
}
