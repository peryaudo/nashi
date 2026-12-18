// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_info_wrong_estimatedTimeRemaining(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: 10)
    p.setUserInfoObject("wrong", forKey: .estimatedTimeRemainingKey)
    r.record("property", p.estimatedTimeRemaining)
}
