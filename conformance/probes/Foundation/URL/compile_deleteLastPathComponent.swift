// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_compile_deleteLastPathComponent(_ r: Recorder) {
    let reference: (inout URL) -> Void = { $0.deleteLastPathComponent() }
    _ = reference
    r.record("compiled", true)
}
