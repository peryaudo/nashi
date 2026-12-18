// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_compile_ProgressKind(_ r: Recorder) {
    let _: ProgressKind.Type = ProgressKind.self
    r.record("compiled", true)
}
