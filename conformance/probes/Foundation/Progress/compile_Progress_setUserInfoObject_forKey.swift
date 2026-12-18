// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_compile_Progress_setUserInfoObject_forKey(_ r: Recorder) {
    let f: (Progress, Any?, ProgressUserInfoKey) -> Void = { $0.setUserInfoObject($1, forKey: $2) }; _ = f
    r.record("compiled", true)
}
