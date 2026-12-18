// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_compile_Progress_fileTotalCount(_ r: Recorder) {
    let get: (Progress) -> Int? = { $0.fileTotalCount }; _ = get
    let set: (Progress, Int?) -> Void = { $0.fileTotalCount = $1 }; _ = set
    r.record("compiled", true)
}
