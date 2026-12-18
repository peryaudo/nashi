// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_compile_Progress_throughput(_ r: Recorder) {
    let get: (Progress) -> Int? = { $0.throughput }; _ = get
    let set: (Progress, Int?) -> Void = { $0.throughput = $1 }; _ = set
    r.record("compiled", true)
}
