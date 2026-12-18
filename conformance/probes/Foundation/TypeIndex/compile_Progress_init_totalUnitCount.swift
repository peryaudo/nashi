// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_Progress_init_totalUnitCount(_ r: Recorder) {
    let progress = Progress(totalUnitCount: 12)
    r.record("total", progress.totalUnitCount)
    r.record("completed", progress.completedUnitCount)
}
