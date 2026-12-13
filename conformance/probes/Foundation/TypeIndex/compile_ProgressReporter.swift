// SPDX-License-Identifier: Apache-2.0
// Probe of ProgressReporter: the name is not writable with the SDK the oracle builds with; records the fraction of a Foundation Progress after partial completion.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_ProgressReporter(_ r: Recorder) {
    let p = Progress(totalUnitCount: 8)
    p.completedUnitCount = 2
    r.record("fraction", p.fractionCompleted)
}
