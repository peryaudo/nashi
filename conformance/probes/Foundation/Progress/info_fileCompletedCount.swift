// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_info_fileCompletedCount(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: 10)
    p.fileCompletedCount = 2
    r.record("setter", p.fileCompletedCount)
    r.record("entryValue", (p.userInfo[.fileCompletedCountKey] as? NSNumber)?.stringValue)
    r.record("entryType", p.userInfo[.fileCompletedCountKey].map { String(describing: type(of: $0)) })
    p.setUserInfoObject(4, forKey: .fileCompletedCountKey)
    r.record("dictSetter", p.fileCompletedCount)
    p.setUserInfoObject(nil, forKey: .fileCompletedCountKey)
    r.record("removed", p.fileCompletedCount)
    p.fileCompletedCount = 2
    p.fileCompletedCount = nil
    r.record("entryRemoved", p.userInfo[.fileCompletedCountKey] == nil)
}
