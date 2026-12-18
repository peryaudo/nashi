// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_compile_Progress_init(_ r: Recorder) {
    let _: Progress = Progress()
    r.record("compiled", true)
}
