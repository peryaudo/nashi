// SPDX-License-Identifier: Apache-2.0
// B12: whether a [String?] as NSArray builds.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_b12_optional_strings_builds(_ r: Recorder) {
    let s: [String?] = ["a", nil]
    let a = s as NSArray
    _ = a
    r.record("compiled", true)
}
