// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_info_wrong_fileURL(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: 10)
    p.setUserInfoObject("wrong", forKey: .fileURLKey)
    r.record("stored", p.userInfo[.fileURLKey] as? String)
    p.setUserInfoObject(URL(string: "file:///example/nearest.txt"), forKey: .fileURLKey)
    r.record("valid", p.fileURL?.absoluteString)
    p.setUserInfoObject(nil, forKey: .fileURLKey)
    r.record("cleared", p.fileURL == nil)
}
