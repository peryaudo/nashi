// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_compile_Progress_addChild_withPendingUnitCount(_ r: Recorder) {
    let f: (Progress, Progress, Int64) -> Void = { $0.addChild($1, withPendingUnitCount: $2) }; _ = f
    r.record("compiled", true)
}
