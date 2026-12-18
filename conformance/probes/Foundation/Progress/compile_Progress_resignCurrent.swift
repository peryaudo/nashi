// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_compile_Progress_resignCurrent(_ r: Recorder) {
    let f: (Progress) -> Void = { $0.resignCurrent() }; _ = f
    r.record("compiled", true)
}
