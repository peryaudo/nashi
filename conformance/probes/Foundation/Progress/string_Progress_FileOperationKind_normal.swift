// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_string_Progress_FileOperationKind_normal(_ r: Recorder) {
    let a = Progress.FileOperationKind("custom")
    let b = Progress.FileOperationKind(rawValue: "custom")
    r.record("raw", a.rawValue)
    r.record("equal", a == b)
    r.record("dictionary", [a: 5][b])
}
