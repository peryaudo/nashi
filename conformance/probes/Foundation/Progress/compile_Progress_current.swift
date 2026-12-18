// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_compile_Progress_current(_ r: Recorder) {
    let _: Progress? = Progress.current()
    r.record("compiled", true)
}
