// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_compile_Progress_isIndeterminate(_ r: Recorder) {
    let get: (Progress) -> Bool = { $0.isIndeterminate }; _ = get
    r.record("compiled", true)
}
