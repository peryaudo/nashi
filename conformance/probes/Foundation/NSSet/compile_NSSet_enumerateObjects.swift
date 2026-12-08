// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSet.enumerateObjects(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSSet_enumerateObjects(_ r: Recorder) {
    let f: (NSSet, (Any, UnsafeMutablePointer<ObjCBool>) -> Void) -> Void = { s, b in s.enumerateObjects(b) }
    _ = f
    r.record("compiled", true)
}
