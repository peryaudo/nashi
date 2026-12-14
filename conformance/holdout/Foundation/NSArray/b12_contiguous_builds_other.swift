// SPDX-License-Identifier: Apache-2.0
// B12: whether a ContiguousArray of strings as AnyObject is an NSArray.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_b12_contiguous_builds_other(_ r: Recorder) {
    let s: ContiguousArray<String> = ["", "r s"]
    let o = s as AnyObject
    r.record("is_nsarray", o is NSArray)
}
