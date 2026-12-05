// SPDX-License-Identifier: Apache-2.0
// T12: pathsMatchingExtensions(["txt"]) on a.txt, "7", b.txt, the number of t12 written as a string.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_t12_paths_with_digit_string(_ r: Recorder) {
    let a = NSArray(array: ["a.txt", "7", "b.txt"])
    r.record("result", a.pathsMatchingExtensions(["txt"]))
}
