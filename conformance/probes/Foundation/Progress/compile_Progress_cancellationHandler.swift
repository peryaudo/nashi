// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_compile_Progress_cancellationHandler(_ r: Recorder) {
    let get: (Progress) -> (@Sendable () -> Void)? = { $0.cancellationHandler }; _ = get
    let set: (Progress, (@Sendable () -> Void)?) -> Void = { $0.cancellationHandler = $1 }; _ = set
    r.record("compiled", true)
}
