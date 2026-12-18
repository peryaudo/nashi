// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_compile_Progress_kind(_ r: Recorder) {
    let get: (Progress) -> ProgressKind? = { $0.kind }; _ = get
    let set: (Progress, ProgressKind?) -> Void = { $0.kind = $1 }; _ = set
    r.record("compiled", true)
}
