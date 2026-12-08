// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSIndexSetIterator.Element: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSIndexSet_compile_NSIndexSetIterator_Element(_ r: Recorder) {
    let t: NSIndexSetIterator.Element.Type = Int.self
    _ = t
    r.record("compiled", true)
}
