// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSet.customMirror: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSSet_customMirror(_ r: Recorder) {
    func mirror<T: CustomReflectable>(_ value: T) -> Mirror { value.customMirror }
    let f: (NSSet) -> Mirror = { $0.customMirror }
    let g = mirror(NSSet())
    _ = (f, g)
    r.record("compiled", true)
}
