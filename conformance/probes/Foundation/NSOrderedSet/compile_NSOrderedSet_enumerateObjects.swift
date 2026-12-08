// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSOrderedSet_enumerateObjects: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSOrderedSet_enumerateObjects(_ r: Recorder) {
    let f: (NSOrderedSet, (Any, Int, UnsafeMutablePointer<ObjCBool>) -> Void) -> Void = { $0.enumerateObjects($1) }
    _ = f
    r.record("compiled", true)
}
