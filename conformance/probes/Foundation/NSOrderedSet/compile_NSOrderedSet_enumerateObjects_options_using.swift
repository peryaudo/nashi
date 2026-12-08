// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSOrderedSet_enumerateObjects_options_using: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSOrderedSet_enumerateObjects_options_using(_ r: Recorder) {
    let f: (NSOrderedSet, NSEnumerationOptions, (Any, Int, UnsafeMutablePointer<ObjCBool>) -> Void) -> Void = { $0.enumerateObjects(options: $1, using: $2) }
    _ = f
    r.record("compiled", true)
}
