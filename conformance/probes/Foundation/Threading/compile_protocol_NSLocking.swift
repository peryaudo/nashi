// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_protocol_NSLocking(_ r: Recorder) {
    let existential: (any NSLocking)? = nil
    _ = existential
    r.record("compiled", true)
}
