// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_info_fileURL(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: 10)
    p.fileURL = URL(string: "file:///example/a.txt")!
    r.record("setter", p.fileURL.map { $0.absoluteString })
    r.record("entryValue", (p.userInfo[.fileURLKey] as? URL)?.absoluteString)
    r.record("entryType", p.userInfo[.fileURLKey].map { String(describing: type(of: $0)) })
    p.setUserInfoObject(URL(string: "file:///example/b.txt")!, forKey: .fileURLKey)
    r.record("dictSetter", p.fileURL.map { $0.absoluteString })
    p.setUserInfoObject(nil, forKey: .fileURLKey)
    r.record("removed", p.fileURL.map { $0.absoluteString })
    p.fileURL = URL(string: "file:///example/a.txt")!
    p.fileURL = nil
    r.record("entryRemoved", p.userInfo[.fileURLKey] == nil)
}
