// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_compile_ProgressReporting_progress(_ r: Recorder) {
    let f: (any ProgressReporting) -> Progress = { $0.progress }; _ = f
    r.record("compiled", true)
}
