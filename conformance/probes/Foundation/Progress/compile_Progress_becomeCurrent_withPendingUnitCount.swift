// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_compile_Progress_becomeCurrent_withPendingUnitCount(_ r: Recorder) {
    let f: (Progress, Int64) -> Void = { $0.becomeCurrent(withPendingUnitCount: $1) }; _ = f
    r.record("compiled", true)
}
