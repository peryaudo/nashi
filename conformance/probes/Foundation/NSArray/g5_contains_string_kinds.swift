// SPDX-License-Identifier: Apache-2.0
// G5: contains(_:) of c given as a Swift String, an NSString and an NSMutableString, on the strings a to e.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

func probe_Foundation_NSArray_g5_contains_string_kinds(_ r: Recorder) {
    let a = strs(["a", "b", "c", "d", "e"])
    r.record("swift_string", a.contains("c"))
    r.record("nsstring", a.contains(NSString(string: "c")))
    r.record("nsmutablestring", a.contains(NSMutableString(string: "c")))
}
