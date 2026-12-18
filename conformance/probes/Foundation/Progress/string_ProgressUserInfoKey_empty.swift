// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_string_ProgressUserInfoKey_empty(_ r: Recorder) {
    let a = ProgressUserInfoKey("")
    let b = ProgressUserInfoKey(rawValue: "")
    r.record("raw", a.rawValue)
    r.record("equal", a == b)
    r.record("dictionary", [a: 5][b])
}
