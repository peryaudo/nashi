// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_compile_Progress_localizedAdditionalDescription(_ r: Recorder) {
    let get: (Progress) -> String? = { $0.localizedAdditionalDescription }; _ = get
    let set: (Progress, String?) -> Void = { $0.localizedAdditionalDescription = $1 }; _ = set
    r.record("compiled", true)
}
