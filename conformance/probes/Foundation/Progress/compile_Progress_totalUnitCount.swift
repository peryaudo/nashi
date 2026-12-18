// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_compile_Progress_totalUnitCount(_ r: Recorder) {
    let get: (Progress) -> Int64 = { $0.totalUnitCount }; _ = get
    let set: (Progress, Int64) -> Void = { $0.totalUnitCount = $1 }; _ = set
    r.record("compiled", true)
}
