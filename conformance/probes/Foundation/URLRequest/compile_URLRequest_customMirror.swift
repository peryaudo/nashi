// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_URLRequest_customMirror(_ r: Recorder) {
    let f: (URLRequest) -> Mirror = { $0.customMirror }
    _ = f
    r.record("compiled", true)
}
