// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_info_wrong_throughput(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: 10)
    p.setUserInfoObject("wrong", forKey: .throughputKey)
    r.record("property", p.throughput)
}
