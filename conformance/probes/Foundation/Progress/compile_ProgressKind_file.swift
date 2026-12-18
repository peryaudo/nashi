// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_compile_ProgressKind_file(_ r: Recorder) {
    let _: ProgressKind = ProgressKind.file
    r.record("compiled", true)
}
