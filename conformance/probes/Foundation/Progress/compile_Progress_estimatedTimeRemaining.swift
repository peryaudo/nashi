// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_compile_Progress_estimatedTimeRemaining(_ r: Recorder) {
    let get: (Progress) -> TimeInterval? = { $0.estimatedTimeRemaining }; _ = get
    let set: (Progress, TimeInterval?) -> Void = { $0.estimatedTimeRemaining = $1 }; _ = set
    r.record("compiled", true)
}
