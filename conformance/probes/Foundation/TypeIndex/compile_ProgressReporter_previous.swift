// SPDX-License-Identifier: Apache-2.0
// Probe of ProgressReporter_previous: records the fraction of a Foundation Progress whose completed count equals its total.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_ProgressReporter_previous(_ r: Recorder) {
    let p = Progress(totalUnitCount: 3)
    p.completedUnitCount = 3
    r.record("fractionWhenDone", p.fractionCompleted)
}
