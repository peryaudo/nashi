// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_compile_Progress_performAsCurrent_withPendingUnitCount_using(_ r: Recorder) {
    let f: (Progress, Int64) -> String = { $0.performAsCurrent(withPendingUnitCount: $1) { "result" } }; _ = f
    r.record("compiled", true)
}
