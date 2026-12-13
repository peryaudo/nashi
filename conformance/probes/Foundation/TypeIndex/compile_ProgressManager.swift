// SPDX-License-Identifier: Apache-2.0
// Probe of ProgressManager: the name is not writable with the SDK the oracle builds with; records the fraction of the Foundation Progress that a weighted child completes.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_ProgressManager(_ r: Recorder) {
    let parent = Progress(totalUnitCount: 10)
    parent.becomeCurrent(withPendingUnitCount: 4)
    let child = Progress(totalUnitCount: 2)
    parent.resignCurrent()
    child.completedUnitCount = 2
    r.record("parentFraction", parent.fractionCompleted)
}
