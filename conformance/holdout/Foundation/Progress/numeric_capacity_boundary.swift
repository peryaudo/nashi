// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_numeric_capacity_boundary(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: 10)
    p.setUserInfoObject(NSNumber(value: UInt64(Int64.max) + 1), forKey: .throughputKey)
    r.record("stored", (p.userInfo[.throughputKey] as? NSNumber)?.stringValue)
    r.record("property", p.throughput.map { String($0) })
}
