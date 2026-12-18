// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_Progress_isIndeterminate(_ r: Recorder) {
    let progress = Progress(totalUnitCount: 5)
    r.record("isIndeterminate", progress.isIndeterminate)
}
