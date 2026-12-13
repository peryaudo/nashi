// SPDX-License-Identifier: Apache-2.0
// Probe of Subprogress: the name is not writable with the SDK the oracle builds with; records the indeterminate state of a Foundation Progress with an unknown total.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_Subprogress(_ r: Recorder) {
    let p = Progress(totalUnitCount: -1)
    r.record("isIndeterminate", p.isIndeterminate)
}
