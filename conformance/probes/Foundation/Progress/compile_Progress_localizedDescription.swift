// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_compile_Progress_localizedDescription(_ r: Recorder) {
    let get: (Progress) -> String? = { $0.localizedDescription }; _ = get
    let set: (Progress, String?) -> Void = { $0.localizedDescription = $1 }; _ = set
    r.record("compiled", true)
}
