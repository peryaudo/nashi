// SPDX-License-Identifier: Apache-2.0
// T12: pathsMatchingExtensions(["txt"]) on a.txt, 7, b.txt. May end the process.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_t12_paths_with_number(_ r: Recorder) {
    let a = NSArray(array: ["a.txt", 7, "b.txt"] as [Any])
    r.record("result", a.pathsMatchingExtensions(["txt"]))
}
