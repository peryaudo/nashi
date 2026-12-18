// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_range_fileCompletedCount_unsigned(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: 10)
    p.setUserInfoObject(NSNumber(value: UInt64.max), forKey: .fileCompletedCountKey)
    r.record("stored", (p.userInfo[.fileCompletedCountKey] as? NSNumber)?.stringValue)
    r.record("property", p.fileCompletedCount.map { String($0) })
}
