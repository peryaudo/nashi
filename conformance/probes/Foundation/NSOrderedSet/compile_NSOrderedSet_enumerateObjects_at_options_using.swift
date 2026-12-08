// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSOrderedSet_enumerateObjects_at_options_using: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSOrderedSet_enumerateObjects_at_options_using(_ r: Recorder) {
    let f: (NSOrderedSet, IndexSet, NSEnumerationOptions, (Any, Int, UnsafeMutablePointer<ObjCBool>) -> Void) -> Void = { $0.enumerateObjects(at: $1, options: $2, using: $3) }
    _ = f
    r.record("compiled", true)
}
