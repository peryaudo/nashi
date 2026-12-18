// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_compile_Progress_userInfo(_ r: Recorder) {
    let get: (Progress) -> [ProgressUserInfoKey : Any] = { $0.userInfo }; _ = get
    r.record("compiled", true)
}
