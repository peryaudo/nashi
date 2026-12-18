// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_info_throughput(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: 10)
    p.throughput = 15
    r.record("setter", p.throughput)
    r.record("entryValue", (p.userInfo[.throughputKey] as? NSNumber)?.stringValue)
    r.record("entryType", p.userInfo[.throughputKey].map { String(describing: type(of: $0)) })
    p.setUserInfoObject(25, forKey: .throughputKey)
    r.record("dictSetter", p.throughput)
    p.setUserInfoObject(nil, forKey: .throughputKey)
    r.record("removed", p.throughput)
    p.throughput = 15
    p.throughput = nil
    r.record("entryRemoved", p.userInfo[.throughputKey] == nil)
}
