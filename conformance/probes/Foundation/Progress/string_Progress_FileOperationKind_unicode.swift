// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_string_Progress_FileOperationKind_unicode(_ r: Recorder) {
    let a = Progress.FileOperationKind("é")
    let b = Progress.FileOperationKind(rawValue: "é")
    r.record("raw", a.rawValue)
    r.record("equal", a == b)
    r.record("dictionary", [a: 5][b])
}
