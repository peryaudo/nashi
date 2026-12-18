// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_compile_Progress_isCancelled(_ r: Recorder) {
    let get: (Progress) -> Bool = { $0.isCancelled }; _ = get
    r.record("compiled", true)
}
