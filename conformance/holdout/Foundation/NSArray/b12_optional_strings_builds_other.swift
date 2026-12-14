// SPDX-License-Identifier: Apache-2.0
// B12: whether a [String?] as NSArray builds.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_b12_optional_strings_builds_other(_ r: Recorder) {
    let s: [String?] = ["p q", nil]
    let a = s as NSArray
    _ = a
    r.record("compiled", true)
}
