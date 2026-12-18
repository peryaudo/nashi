// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_compile_Progress_fractionCompleted(_ r: Recorder) {
    let get: (Progress) -> Double = { $0.fractionCompleted }; _ = get
    r.record("compiled", true)
}
