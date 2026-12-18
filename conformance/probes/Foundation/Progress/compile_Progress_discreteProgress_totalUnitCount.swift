// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_compile_Progress_discreteProgress_totalUnitCount(_ r: Recorder) {
    let _: Progress = Progress.discreteProgress(totalUnitCount: 3)
    r.record("compiled", true)
}
