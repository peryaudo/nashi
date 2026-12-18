// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_compile_Progress_isPaused(_ r: Recorder) {
    let get: (Progress) -> Bool = { $0.isPaused }; _ = get
    r.record("compiled", true)
}
