// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_compile_Progress_completedUnitCount(_ r: Recorder) {
    let get: (Progress) -> Int64 = { $0.completedUnitCount }; _ = get
    let set: (Progress, Int64) -> Void = { $0.completedUnitCount = $1 }; _ = set
    r.record("compiled", true)
}
