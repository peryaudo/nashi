// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_info_fileTotalCount(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: 10)
    p.fileTotalCount = 3
    r.record("setter", p.fileTotalCount)
    r.record("entryValue", (p.userInfo[.fileTotalCountKey] as? NSNumber)?.stringValue)
    r.record("entryType", p.userInfo[.fileTotalCountKey].map { String(describing: type(of: $0)) })
    p.setUserInfoObject(5, forKey: .fileTotalCountKey)
    r.record("dictSetter", p.fileTotalCount)
    p.setUserInfoObject(nil, forKey: .fileTotalCountKey)
    r.record("removed", p.fileTotalCount)
    p.fileTotalCount = 3
    p.fileTotalCount = nil
    r.record("entryRemoved", p.userInfo[.fileTotalCountKey] == nil)
}
