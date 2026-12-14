// SPDX-License-Identifier: Apache-2.0
// B12: whether an ArraySlice of strings as AnyObject is an NSArray.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_b12_slice_builds(_ r: Recorder) {
    let s: ArraySlice<String> = ["a", "b"]
    let o = s as AnyObject
    r.record("is_nsarray", o is NSArray)
}
