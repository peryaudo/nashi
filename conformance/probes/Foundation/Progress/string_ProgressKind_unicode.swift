// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_string_ProgressKind_unicode(_ r: Recorder) {
    let a = ProgressKind("é")
    let b = ProgressKind(rawValue: "é")
    r.record("raw", a.rawValue)
    r.record("equal", a == b)
    r.record("dictionary", [a: 5][b])
}
