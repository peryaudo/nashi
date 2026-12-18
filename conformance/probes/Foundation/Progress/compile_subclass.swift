// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Child: Progress, @unchecked Sendable {
    override func cancel() { super.cancel() }
    override var completedUnitCount: Int64 {
        get { super.completedUnitCount }
        set { super.completedUnitCount = newValue }
    }
}

func probe_Foundation_Progress_compile_subclass(_ r: Recorder) {
    r.record("compiled", true)
}
