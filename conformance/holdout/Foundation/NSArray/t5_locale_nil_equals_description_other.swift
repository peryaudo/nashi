// SPDX-License-Identifier: Apache-2.0
// T5: description(withLocale: nil) against description, for numbers and for an array holding an empty array.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift integers.
private func nums(_ v: [Int]) -> NSArray { NSArray(array: v) }

func probe_Foundation_NSArray_t5_locale_nil_equals_description_other(_ r: Recorder) {
    let a = nums([1, 22])
    let n = NSArray(array: [NSArray(), "z"])
    r.record("flat", a.description(withLocale: nil) == a.description)
    r.record("nested", n.description(withLocale: nil) == n.description)
}
