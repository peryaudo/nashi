// SPDX-License-Identifier: Apache-2.0
// T5: description(withLocale: nil) of a set of one string: whether it equals description.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

func probe_Foundation_NSSet_t5_locale_nil_string(_ r: Recorder) {
    let s = sset(["a"])
    r.record("equal", s.description(withLocale: nil) == s.description)
}
