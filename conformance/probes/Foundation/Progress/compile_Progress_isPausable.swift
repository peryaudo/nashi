// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_compile_Progress_isPausable(_ r: Recorder) {
    let get: (Progress) -> Bool = { $0.isPausable }; _ = get
    let set: (Progress, Bool) -> Void = { $0.isPausable = $1 }; _ = set
    r.record("compiled", true)
}
