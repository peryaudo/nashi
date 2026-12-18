// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_compile_Progress_pausingHandler(_ r: Recorder) {
    let get: (Progress) -> (@Sendable () -> Void)? = { $0.pausingHandler }; _ = get
    let set: (Progress, (@Sendable () -> Void)?) -> Void = { $0.pausingHandler = $1 }; _ = set
    r.record("compiled", true)
}
