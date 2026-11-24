// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the text that describes the value of the custom mirror's
// first child.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_mirror_child_text(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    let value = Mirror(reflecting: s).children.first?.value
    r.record("text", value.map { String(describing: $0) })
}
