// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_compile_Progress_init_totalUnitCount(_ r: Recorder) {
    let _: Progress = Progress(totalUnitCount: 3)
    r.record("compiled", true)
}
