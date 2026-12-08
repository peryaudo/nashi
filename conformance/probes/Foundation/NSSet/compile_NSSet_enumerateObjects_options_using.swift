// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSet.enumerateObjects(options:using:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSSet_enumerateObjects_options_using(_ r: Recorder) {
    let f: (NSSet, NSEnumerationOptions, (Any, UnsafeMutablePointer<ObjCBool>) -> Void) -> Void = { s, o, b in s.enumerateObjects(options: o, using: b) }
    let g: (NSSet) -> Void = { $0.enumerateObjects(using: { _, _ in }) }
    _ = (f, g)
    r.record("compiled", true)
}
