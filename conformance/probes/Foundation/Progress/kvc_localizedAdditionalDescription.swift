// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_kvc_localizedAdditionalDescription(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: 10)
    p.completedUnitCount = 2
    p.kind = .file
    p.throughput = 2000
    p.fileTotalCount = 3
    p.fileCompletedCount = 1
    p.estimatedTimeRemaining = 60
    p.fileOperationKind = .copying
    p.fileURL = URL(string: "file:///example/a.txt")
    let value = p.value(forKey: "localizedAdditionalDescription")
    r.record("type", value.map { String(describing: type(of: $0)) })
    if let v = value as? NSNumber { r.record("number", v.stringValue) }
    else if let v = value as? String { r.record("string", v) }
    else if let v = value as? URL { r.record("url", v.absoluteString) }
    else if let v = value as? [String: Any] { r.record("keys", v.keys.sorted()) }
}
