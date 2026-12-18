// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_string_ProgressUserInfoKey_normal(_ r: Recorder) {
    let a = ProgressUserInfoKey("custom")
    let b = ProgressUserInfoKey(rawValue: "custom")
    r.record("raw", a.rawValue)
    r.record("equal", a == b)
    r.record("dictionary", [a: 5][b])
}
