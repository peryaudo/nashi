// SPDX-License-Identifier: Apache-2.0
// T3: description(withLocale:indent:) with indent 1 on x, y, z.
import Foundation
import ProbeKit

/// An ordered set of strings made with init(array:).
private func oset(_ a: [String]) -> NSOrderedSet { NSOrderedSet(array: a) }

func probe_Foundation_NSOrderedSet_t3_description_indent_1_other(_ r: Recorder) {
    let d = oset(["x", "y", "z"]).description(withLocale: nil, indent: 1)
    r.record("utf16", d.utf16.map { Int($0) })
}
