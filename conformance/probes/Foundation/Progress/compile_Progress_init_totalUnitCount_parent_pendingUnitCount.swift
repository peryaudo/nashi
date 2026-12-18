// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_compile_Progress_init_totalUnitCount_parent_pendingUnitCount(_ r: Recorder) {
    let f: (Int64, Progress, Int64) -> Progress = { Progress(totalUnitCount: $0, parent: $1, pendingUnitCount: $2) }; _ = f
    r.record("compiled", true)
}
