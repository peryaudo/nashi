// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_info_estimatedTimeRemaining(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: 10)
    p.estimatedTimeRemaining = 1.5
    r.record("setter", p.estimatedTimeRemaining)
    r.record("entryValue", (p.userInfo[.estimatedTimeRemainingKey] as? NSNumber)?.stringValue)
    r.record("entryType", p.userInfo[.estimatedTimeRemainingKey].map { String(describing: type(of: $0)) })
    p.setUserInfoObject(2.25, forKey: .estimatedTimeRemainingKey)
    r.record("dictSetter", p.estimatedTimeRemaining)
    p.setUserInfoObject(nil, forKey: .estimatedTimeRemainingKey)
    r.record("removed", p.estimatedTimeRemaining)
    p.estimatedTimeRemaining = 1.5
    p.estimatedTimeRemaining = nil
    r.record("entryRemoved", p.userInfo[.estimatedTimeRemainingKey] == nil)
}
