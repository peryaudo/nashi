// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_compile_Progress_isCancellable(_ r: Recorder) {
    let get: (Progress) -> Bool = { $0.isCancellable }; _ = get
    let set: (Progress, Bool) -> Void = { $0.isCancellable = $1 }; _ = set
    r.record("compiled", true)
}
