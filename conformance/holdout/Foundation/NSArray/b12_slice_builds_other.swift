// SPDX-License-Identifier: Apache-2.0
// B12: whether an ArraySlice of two strings as NSArray builds.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_b12_slice_builds_other(_ r: Recorder) {
    let s: ArraySlice<String> = ["t", "u v"]
    let a = s as NSArray
    _ = a
    r.record("compiled", true)
}
