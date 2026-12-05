// SPDX-License-Identifier: Apache-2.0
// T5: description(withLocale: nil) against description, for a, b and for the nested array of T4.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

func probe_Foundation_NSArray_t5_locale_nil_equals_description(_ r: Recorder) {
    let a = strs(["a", "b"])
    let n = NSArray(array: [strs(["a", "b"])])
    r.record("flat", a.description(withLocale: nil) == a.description)
    r.record("nested", n.description(withLocale: nil) == n.description)
}
