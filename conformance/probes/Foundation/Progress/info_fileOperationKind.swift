// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_info_fileOperationKind(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: 10)
    p.fileOperationKind = Progress.FileOperationKind.copying
    r.record("setter", p.fileOperationKind?.rawValue)
    r.record("entryValue", (p.userInfo[.fileOperationKindKey] as? String))
    r.record("entryType", p.userInfo[.fileOperationKindKey].map { String(describing: type(of: $0)) })
    p.setUserInfoObject(Progress.FileOperationKind.receiving, forKey: .fileOperationKindKey)
    r.record("dictSetter", p.fileOperationKind?.rawValue)
    p.setUserInfoObject(nil, forKey: .fileOperationKindKey)
    r.record("removed", p.fileOperationKind?.rawValue)
    p.fileOperationKind = Progress.FileOperationKind.copying
    p.fileOperationKind = nil
    r.record("entryRemoved", p.userInfo[.fileOperationKindKey] == nil)
}
