// SPDX-License-Identifier: Apache-2.0
// B12: whether a ContiguousArray of two strings as NSArray builds.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_b12_contiguous_builds_other(_ r: Recorder) {
    let s: ContiguousArray<String> = ["", "r s"]
    let a = s as NSArray
    _ = a
    r.record("compiled", true)
}
